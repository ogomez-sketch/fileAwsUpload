import { LightningElement } from 'lwc';
import getPresignedUrl from '@salesforce/apex/S3UploadService.getPresignedUrl';

export default class UploadToS3 extends LightningElement {
    file;

    handleFileChange(event) {
        const file = event.target.files[0];
        if (!file) return;

        this.file = file;
        this.uploadFileToS3();
    }

    async uploadFileToS3() {
        try {
            const presignedUrl = await getPresignedUrl({
                fileName: this.file.name,
                contentType: this.file.type
            });
            console.log('✅ URL presignada:', presignedUrl);
            const response = await fetch(presignedUrl, {
                method: 'PUT',
                headers: {
                    'Content-Type': this.file.type
                },
                body: this.file
            });

            if (response.ok) {
                console.log('✅ Archivo subido exitosamente a S3');
                alert('Subido correctamente a S3');
            } else {
                console.error('❌ Fallo en el upload:', response.status, await response.text());
                alert('Error al subir archivo');
            }
        } catch (error) {
            console.error('❌ Error:', error);
            alert('Error inesperado');
        }
    }
}