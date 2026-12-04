import React, { useState } from 'react';

interface SmartImageProps extends Omit<React.ImgHTMLAttributes<HTMLImageElement>, 'src'> {
  basePath: string;
}

/**
 * Tenta carregar a versão .jpg (imagens reais), depois .png e faz fallback para .svg.
 */
export function SmartImage({ basePath, ...props }: SmartImageProps) {
  const [ext, setExt] = useState<'jpg' | 'png' | 'svg'>('jpg');

  return (
    <img
      {...props}
      src={`${basePath}.${ext}`}
      onError={() => {
        if (ext === 'jpg') setExt('png');
        else if (ext === 'png') setExt('svg');
      }}
    />
  );
}
