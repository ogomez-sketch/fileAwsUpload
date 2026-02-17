// AWSS3Service.cls
public with sharing class AWSS3Service {
    // Nombre API del Named Credential configurado en Salesforce.
    // ¡IMPORTANTE! Ajusta esto al nombre API de tu Named Credential (ej. 'callout:AWS_S3_Credentials')
    private static final String NAMED_CREDENTIAL_NAME = 'callout:AWS_S3_Credentials'; 
    /**
     * @description Sube un archivo (como cadena Base64) a un bucket de AWS S3.
     * @param fileName El nombre del archivo que se guardará en S3 (ej. 'documento.pdf').
     * @param fileBodyBase64 El contenido binario del archivo codificado en Base64.
     * @param folderPath (Opcional) La ruta de la carpeta dentro del bucket S3 (ej. 'mis_documentos/facturas').
     * @param contentType (Opcional) El tipo MIME del archivo (ej. 'application/pdf', 'image/jpeg', 'text/plain').
     * @return String 'Success' si la carga fue exitosa, o un mensaje de error si falló.
     */
    @AuraEnabled
    public static String uploadFileToS3(String fileName, String fileBodyBase64, String folderPath, String contentType) {
        if (String.isBlank(fileName) || String.isBlank(fileBodyBase64)) {
            throw new AuraHandledException('File name and file body cannot be null or empty.');
        }
        Blob fileBody = EncodingUtil.base64Decode(fileBodyBase64); // Decodificar de Base64 a Blob
        String s3ObjectKey = (String.isNotBlank(folderPath) ? folderPath + '/' : '') + fileName;
        String encodedS3ObjectKey = EncodingUtil.urlEncode(s3ObjectKey, 'UTF-8');
        HttpRequest req = new HttpRequest();
        req.setMethod('PUT');
        req.setEndpoint(NAMED_CREDENTIAL_NAME + '/' + encodedS3ObjectKey);
        req.setHeader('Content-Type', String.isNotBlank(contentType) ? contentType : 'application/octet-stream');
        req.setBodyAsBlob(fileBody);
        req.setTimeout(60000); // 60 segundos de timeout
        Http http = new Http();
        HTTPResponse res;
        try {
            res = http.send(req);
            if (res.getStatusCode() == 200) {
                System.debug('AWSS3Service: File uploaded successfully to S3. Status: ' + res.getStatus());
                return 'Success';
            } else {
                String errorMessage = 'Failed to upload file to S3. Status Code: ' + res.getStatusCode() + ', Status: ' + res.getStatus() + ', Body: ' + res.getBody();
                System.debug('AWSS3Service: ' + errorMessage);
                throw new AuraHandledException(errorMessage); // Usar AuraHandledException para LWC
            }
        } catch (System.CalloutException e) {
            System.debug('AWSS3Service: Callout Exception during file upload: ' + e.getMessage());
            throw new AuraHandledException('Error uploading file to S3: ' + e.getMessage());
        } catch (Exception e) {
            System.debug('AWSS3Service: Unexpected Exception during file upload: ' + e.getMessage());
            throw new AuraHandledException('An unexpected error occurred: ' + e.getMessage());
        }
    }
    /**
     * @description Descarga un archivo desde un bucket de AWS S3 y lo devuelve como cadena Base64.
     * @param fileName El nombre del archivo en S3 (ej. 'documento.pdf').
     * @param folderPath (Opcional) La ruta de la carpeta dentro del bucket S3.
     * @return String El contenido binario del archivo descargado codificado en Base64.
     */
    @AuraEnabled
    public static String downloadFileFromS3(String fileName, String folderPath) {
        if (String.isBlank(fileName)) {
            throw new AuraHandledException('File name cannot be null or empty for download.');
        }
        String s3ObjectKey = (String.isNotBlank(folderPath) ? folderPath + '/' : '') + fileName;
        String encodedS3ObjectKey = EncodingUtil.urlEncode(s3ObjectKey, 'UTF-8');
        HttpRequest req = new HttpRequest();
        req.setMethod('GET');
        req.setEndpoint(NAMED_CREDENTIAL_NAME + '/' + encodedS3ObjectKey);
        req.setTimeout(60000);
        Http http = new Http();
        HTTPResponse res;
        try {
            res = http.send(req);
            if (res.getStatusCode() == 200) {
                System.debug('AWSS3Service: File downloaded successfully from S3. Status: ' + res.getStatus());
                return EncodingUtil.base64Encode(res.getBodyAsBlob()); // Codificar a Base64 para LWC
            } else {
                String errorMessage = 'Failed to download file from S3. Status Code: ' + res.getStatusCode() + ', Status: ' + res.getStatus() + ', Body: ' + res.getBody();
                System.debug('AWSS3Service: ' + errorMessage);
                throw new AuraHandledException(errorMessage);
            }
        } catch (System.CalloutException e) {
            System.debug('AWSS3Service: Callout Exception during file download: ' + e.getMessage());
            throw new AuraHandledException('Error downloading file from S3: ' + e.getMessage());
        } catch (Exception e) {
            System.debug('AWSS3Service: Unexpected Exception during file download: ' + e.getMessage());
            throw new AuraHandledException('An unexpected error occurred: ' + e.getMessage());
        }
    }
    // El método deleteFileFromS3 no necesita cambios si no lo vas a usar desde LWC,
    // pero si lo haces, también deberías marcarlo con @AuraEnabled y usar AuraHandledException.
    // @AuraEnabled
    // public static String deleteFileFromS3(String fileName, String folderPath) { ... }
}