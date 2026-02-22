import { createClient } from '@supabase/supabase-js';

// Load from environment variables
const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL;
const SUPABASE_KEY = import.meta.env.VITE_SUPABASE_ANON_KEY;
const BUCKET_NAME = 'image'; // Ensure this bucket exists in your Supabase Storage

export interface IStorageService {
    uploadImage(file: File): Promise<string>;
}

export class StorageService implements IStorageService {
    private client;

    constructor() {
        if (!SUPABASE_URL || !SUPABASE_KEY) {
            console.error('Supabase URL or Key missing. Check .env file.');
        }
        this.client = createClient(SUPABASE_URL || '', SUPABASE_KEY || '');
    }

    async uploadImage(file: File): Promise<string> {
        // Sanitize file name
        const fileExt = file.name.split('.').pop();
        const baseName = file.name.substring(0, file.name.lastIndexOf('.')).replace(/[^\w\d_]/g, '');
        const fileName = `${Date.now()}_${baseName}.${fileExt}`;

        // Policy requires 'private' folder prefix
        const filePath = `private/${fileName}`;

        const { error: uploadError } = await this.client
            .storage
            .from(BUCKET_NAME)
            .upload(filePath, file);

        if (uploadError) {
            console.error('Supabase upload error:', uploadError);
            throw new Error(`Failed to upload image: ${uploadError.message}`);
        }

        const { data } = this.client
            .storage
            .from(BUCKET_NAME)
            .getPublicUrl(filePath);

        return data.publicUrl;
    }
}
