public class S3UploadService {

    public class PresignedUrlResponse {
        public String upload_url;
    }
    @AuraEnabled (cacheable=false)

    public static String getPresignedUrl(String fileName, String contentType) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        
        // URL completa de tu endpoint de API Gateway (sin Named Credential)
        // Ajusta esta URL a la que uses realmente
        String endpoint = 'https://o0n3zbqajl.execute-api.us-east-2.amazonaws.com/presign';

        request.setEndpoint(endpoint);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');

        Map<String, String> payload = new Map<String, String>{
            'file_name' => fileName,
            'content_type' => contentType
        };

        request.setBody(JSON.serialize(payload));

        HttpResponse response = http.send(request);

        if (response.getStatusCode() == 200) {
            PresignedUrlResponse result = (PresignedUrlResponse) JSON.deserialize(response.getBody(), PresignedUrlResponse.class);
            return result.upload_url;
        } else {
            throw new CalloutException('Error al obtener URL: ' + response.getStatusCode() + ' - ' + response.getBody());
        }
    }
}