import { existsSync } from 'fs';
import { join } from 'path';

import { Injectable, BadRequestException } from '@nestjs/common';


@Injectable()
export class FilesService {
  
    getStaticProductImage( imageName: string ) {

        const dir = join( __dirname, '../../static/products' );
        const path = join( dir, imageName );
        const fallback = join( dir, '_placeholder.jpg' );

        if ( existsSync( path ) ) {
            return path;
        }
        if ( existsSync( fallback ) ) {
            return fallback;
        }

        throw new BadRequestException(`No product found with image ${ imageName }`);
    }


}
