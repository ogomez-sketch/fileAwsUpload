@IsTest
private class AWSS3Service_Test {

    // Constantes para usar en las pruebas
    private static final String TEST_FILE_NAME = 'testFile.txt';
    private static final String TEST_FOLDER_PATH = 'test_folder';
    private static final String TEST_CONTENT_TYPE = 'text/plain';
    private static final String TEST_FILE_CONTENT = 'Este es un contenido de prueba para S3.';
    private static final String TEST_FILE_CONTENT_BASE64 = EncodingUtil.base64Encode(Blob.valueOf(TEST_FILE_CONTENT));

    /**
     * @description Prueba el escenario de una carga de archivo exitosa a S3.
     */
    @IsTest
    static void testUploadFileToS3_Success() {
        Test.startTest();
        // Configura el mock para simular una respuesta HTTP 200 (OK)
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, 'OK', 'Success', null));

        String result = AWSS3Service.uploadFileToS3(TEST_FILE_NAME, TEST_FILE_CONTENT_BASE64, TEST_FOLDER_PATH, TEST_CONTENT_TYPE);

        // Verifica que el resultado sea 'Success'
        System.assertEquals('Success', result, 'La carga debería ser exitosa.');
        Test.stopTest();
    }

    /**
     * @description Prueba el escenario de una carga de archivo fallida a S3 (ej. error 400).
     */
    @IsTest
    static void testUploadFileToS3_Failure() {
        Test.startTest();
        // Configura el mock para simular una respuesta HTTP 400 (Bad Request)
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(400, 'Bad Request', 'Error al subir archivo', null));

        // Espera que se lance una AuraHandledException
        Boolean exceptionThrown = false;
        try {
            AWSS3Service.uploadFileToS3(TEST_FILE_NAME, TEST_FILE_CONTENT_BASE64, TEST_FOLDER_PATH, TEST_CONTENT_TYPE);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('Failed to upload file to S3. Status Code: 400'), 'El mensaje de error debe indicar el código de estado 400.');
        }

        System.assert(exceptionThrown, 'Se debería haber lanzado una AuraHandledException.');
        Test.stopTest();
    }

    /**
     * @description Prueba el escenario donde el nombre del archivo es nulo o vacío durante la carga.
     */
    @IsTest
    static void testUploadFileToS3_MissingFileName() {
        Test.startTest();
        Boolean exceptionThrown = false;
        try {
            AWSS3Service.uploadFileToS3(null, TEST_FILE_CONTENT_BASE64, TEST_FOLDER_PATH, TEST_CONTENT_TYPE);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
            System.assertEquals('File name and file body cannot be null or empty.', e.getMessage(), 'Debe lanzar error si el nombre del archivo es nulo.');
        }
        System.assert(exceptionThrown, 'Se debería haber lanzado una AuraHandledException por nombre de archivo nulo.');
        Test.stopTest();
    }

    /**
     * @description Prueba el escenario donde el cuerpo del archivo es nulo o vacío durante la carga.
     */
    @IsTest
    static void testUploadFileToS3_MissingFileBody() {
        Test.startTest();
        Boolean exceptionThrown = false;
        try {
            AWSS3Service.uploadFileToS3(TEST_FILE_NAME, '', TEST_FOLDER_PATH, TEST_CONTENT_TYPE);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
            System.assertEquals('File name and file body cannot be null or empty.', e.getMessage(), 'Debe lanzar error si el cuerpo del archivo está vacío.');
        }
        System.assert(exceptionThrown, 'Se debería haber lanzado una AuraHandledException por cuerpo de archivo vacío.');
        Test.stopTest();
    }

    /**
     * @description Prueba el escenario de una descarga de archivo exitosa desde S3.
     */
    @IsTest
    static void testDownloadFileFromS3_Success() {
        Test.startTest();
        // Configura el mock para simular una respuesta HTTP 200 (OK) con el contenido del archivo
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, 'OK', null, Blob.valueOf(TEST_FILE_CONTENT)));

        String downloadedContentBase64 = AWSS3Service.downloadFileFromS3(TEST_FILE_NAME, TEST_FOLDER_PATH);

        // Verifica que el contenido descargado coincida con el contenido original
        System.assertEquals(TEST_FILE_CONTENT_BASE64, downloadedContentBase64, 'El contenido descargado debe coincidir con el original.');
        Test.stopTest();
    }

    /**
     * @description Prueba el escenario de una descarga de archivo fallida desde S3 (ej. error 404).
     */
    @IsTest
    static void testDownloadFileFromS3_Failure() {
        Test.startTest();
        // Configura el mock para simular una respuesta HTTP 404 (Not Found)
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(404, 'Not Found', 'Archivo no encontrado', null));

        // Espera que se lance una AuraHandledException
        Boolean exceptionThrown = false;
        try {
            AWSS3Service.downloadFileFromS3(TEST_FILE_NAME, TEST_FOLDER_PATH);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('Failed to download file from S3. Status Code: 404'), 'El mensaje de error debe indicar el código de estado 404.');
        }

        System.assert(exceptionThrown, 'Se debería haber lanzado una AuraHandledException.');
        Test.stopTest();
    }

    /**
     * @description Prueba el escenario donde el nombre del archivo es nulo o vacío durante la descarga.
     */
    @IsTest
    static void testDownloadFileFromS3_MissingFileName() {
        Test.startTest();
        Boolean exceptionThrown = false;
        try {
            AWSS3Service.downloadFileFromS3(null, TEST_FOLDER_PATH);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
            System.assertEquals('File name cannot be null or empty for download.', e.getMessage(), 'Debe lanzar error si el nombre del archivo es nulo para descarga.');
        }
        System.assert(exceptionThrown, 'Se debería haber lanzado una AuraHandledException por nombre de archivo nulo en descarga.');
        Test.stopTest();
    }

    /**
     * @description Prueba el manejo de una System.CalloutException durante la carga.
     */
    @IsTest
    static void testUploadFileToS3_CalloutException() {
        Test.startTest();
        // Configura el mock para simular una CalloutException
        Test.setMock(HttpCalloutMock.class, new CalloutExceptionMock());

        Boolean exceptionThrown = false;
        try {
            AWSS3Service.uploadFileToS3(TEST_FILE_NAME, TEST_FILE_CONTENT_BASE64, TEST_FOLDER_PATH, TEST_CONTENT_TYPE);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('Error uploading file to S3: Mock Callout Exception'), 'Debe capturar y relanzar CalloutException.');
        }
        System.assert(exceptionThrown, 'Se debería haber lanzado una AuraHandledException por CalloutException en carga.');
        Test.stopTest();
    }

    /**
     * @description Prueba el manejo de una System.CalloutException durante la descarga.
     */
    @IsTest
    static void testDownloadFileFromS3_CalloutException() {
        Test.startTest();
        // Configura el mock para simular una CalloutException
        Test.setMock(HttpCalloutMock.class, new CalloutExceptionMock());

        Boolean exceptionThrown = false;
        try {
            AWSS3Service.downloadFileFromS3(TEST_FILE_NAME, TEST_FOLDER_PATH);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('Error downloading file from S3: Mock Callout Exception'), 'Debe capturar y relanzar CalloutException.');
        }
        System.assert(exceptionThrown, 'Se debería haber lanzado una AuraHandledException por CalloutException en descarga.');
        Test.stopTest();
    }

    // --- Clases Mock para simular respuestas HTTP ---

    /**
     * @description Clase mock genérica para simular respuestas HTTP con diferentes códigos de estado y cuerpos.
     */
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private Integer statusCode;
        private String status;
        private String body;
        private Blob bodyAsBlob;

        public MockHttpResponseGenerator(Integer statusCode, String status, String body, Blob bodyAsBlob) {
            this.statusCode = statusCode;
            this.status = status;
            this.body = body;
            this.bodyAsBlob = bodyAsBlob;
        }

        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(statusCode);
            res.setStatus(status);
            if (body != null) {
                res.setBody(body);
            }
            if (bodyAsBlob != null) {
                res.setBodyAsBlob(bodyAsBlob);
            }
            return res;
        }
    }

    /**
     * @description Clase mock para simular un System.CalloutException.
     */
    private class CalloutExceptionMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Lanza una System.CalloutException para simular un error de llamada externa
            throw new System.CalloutException('Mock Callout Exception');
        }
    }
}