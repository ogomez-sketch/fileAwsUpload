// s3FileManager.js
import { LightningElement, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import uploadFileToS3 from '@salesforce/apex/AWSS3Service.uploadFileToS3';
import downloadFileFromS3 from '@salesforce/apex/AWSS3Service.downloadFileFromS3';

export default class S3FileManager extends LightningElement {
    // Propiedades para la carga
    @track selectedFile;
    @track fileName;
    @track fileBase64;
    @track uploadFolderPath = ''; // Carpeta por defecto para la carga

    // Propiedades para la descarga
    @track downloadFileName = '';
    @track downloadFolderPath = ''; // Carpeta por defecto para la descarga

    // Manejador de cambio de archivo seleccionado para la carga
    handleFileChange(event) {
        if (event.target.files.length > 0) {
            this.selectedFile = event.target.files[0];
            this.fileName = this.selectedFile.name;
            this.readFile(this.selectedFile);
        } else {
            this.selectedFile = null;
            this.fileName = '';
            this.fileBase64 = '';
        }
    }

    // Leer el archivo y convertirlo a Base64
    readFile(file) {
        const reader = new FileReader();
        reader.onload = () => {
            const base64 = reader.result.split(',')[1]; // Solo la parte Base64
            this.fileBase64 = base64;
        };
        reader.onerror = (error) => {
            this.showToast('Error', 'Error al leer el archivo: ' + error.target.error.message, 'error');
        };
        reader.readAsDataURL(file); // Lee el archivo como Data URL (que incluye Base64)
    }

    // Manejador de cambio de la carpeta de carga
    handleUploadFolderChange(event) {
        this.uploadFolderPath = event.target.value;
    }

    // Manejador para iniciar la carga del archivo
    handleUploadFile() {
        if (!this.selectedFile) {
            this.showToast('Error', 'Por favor, selecciona un archivo para subir.', 'error');
            return;
        }

        // Obtener el tipo de contenido (MIME type)
        const contentType = this.selectedFile.type || 'application/octet-stream';

        uploadFileToS3({ 
            fileName: this.fileName,
            fileBodyBase64: this.fileBase64,
            folderPath: this.uploadFolderPath,
            contentType: contentType
        })
        .then(result => {
            this.showToast('Éxito', 'Archivo "' + this.fileName + '" subido correctamente a S3.', 'success');
            // Limpiar los campos después de la carga exitosa
            this.selectedFile = null;
            this.fileName = '';
            this.fileBase64 = '';
            // Restablecer el valor del input de tipo file (truco HTML)
            const inputElement = this.template.querySelector('lightning-input[type="file"]');
            if (inputElement) {
                inputElement.value = '';
            }
        })
        .catch(error => {
            console.error('Error al subir archivo a S3:', error);
            this.showToast('Error', 'Error al subir archivo: ' + this.getErrorMessage(error), 'error');
        });
    }

    // Manejador de cambio del nombre del archivo a descargar
    handleDownloadFileChange(event) {
        this.downloadFileName = event.target.value;
    }

    // Manejador de cambio de la carpeta de descarga
    handleDownloadFolderChange(event) {
        this.downloadFolderPath = event.target.value;
    }

    // Manejador para iniciar la descarga del archivo
    handleDownloadFile() {
        if (!this.downloadFileName) {
            this.showToast('Error', 'Por favor, ingresa el nombre del archivo a descargar.', 'error');
            return;
        }

        downloadFileFromS3({ 
            fileName: this.downloadFileName,
            folderPath: this.downloadFolderPath
        })
        .then(base64Content => {
            if (base64Content) {
                // Decodificar Base64 a Blob
                const contentType = this.getFileMimeType(this.downloadFileName); // Intenta adivinar el tipo MIME
                const byteCharacters = atob(base64Content);
                const byteNumbers = new Array(byteCharacters.length);
                for (let i = 0; i < byteCharacters.length; i++) {
                    byteNumbers[i] = byteCharacters.charCodeAt(i);
                }
                const byteArray = new Uint8Array(byteNumbers);
                const blob = new Blob([byteArray], { type: contentType });

                // Crear una URL para el Blob y forzar la descarga
                const url = URL.createObjectURL(blob);
                const a = document.createElement('a');
                a.href = url;
                a.download = this.downloadFileName; // Nombre del archivo para la descarga
                document.body.appendChild(a);
                a.click(); // Simular clic para descargar
                document.body.removeChild(a); // Limpiar el elemento a
                URL.revokeObjectURL(url); // Liberar la URL del Blob

                this.showToast('Éxito', 'Archivo "' + this.downloadFileName + '" descargado correctamente.', 'success');
            } else {
                this.showToast('Error', 'El archivo no fue encontrado o está vacío en S3.', 'error');
            }
        })
        .catch(error => {
            console.error('Error al descargar archivo desde S3:', error);
            this.showToast('Error', 'Error al descargar archivo: ' + this.getErrorMessage(error), 'error');
        });
    }

    // Función auxiliar para mostrar notificaciones Toast
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }

    // Función auxiliar para obtener un mensaje de error legible
    getErrorMessage(error) {
        if (error.body && error.body.message) {
            return error.body.message; // Mensaje de AuraHandledException de Apex
        } else if (error.message) {
            return error.message; // Mensaje de error genérico de JS
        }
        return 'Ocurrió un error desconocido.';
    }

    // Función auxiliar para adivinar el tipo MIME basado en la extensión del archivo (muy básico)
    getFileMimeType(filename) {
        const extension = filename.split('.').pop().toLowerCase();
        switch (extension) {
            case 'txt': return 'text/plain';
            case 'pdf': return 'application/pdf';
            case 'jpg':
            case 'jpeg': return 'image/jpeg';
            case 'png': return 'image/png';
            case 'gif': return 'image/gif';
            case 'doc': return 'application/msword';
            case 'docx': return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
            case 'xls': return 'application/vnd.ms-excel';
            case 'xlsx': return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
            case 'csv': return 'text/csv';
            // Agrega más tipos según sea necesario
            default: return 'application/octet-stream';
        }
    }
    get isUploadDisabled() {
    return !this.selectedFile;
    }
    get isDownloadDisabled() {
    return !this.downloadFileName;
    }


}