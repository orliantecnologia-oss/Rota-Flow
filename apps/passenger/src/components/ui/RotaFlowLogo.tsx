import React from 'react';

interface RotaFlowLogoProps {
  variant?: 'light' | 'dark';
  size?: 'sm' | 'md' | 'lg';
}

export function RotaFlowLogo({ variant = 'dark', size = 'md' }: RotaFlowLogoProps) {
  const dims = size === 'lg' ? 'h-12' : size === 'sm' ? 'h-7' : 'h-9';
  const textSize = size === 'lg' ? 'text-3xl' : size === 'sm' ? 'text-lg' : 'text-xl';
  const rotaColor = variant === 'light' ? 'text-white' : 'text-navy-900';

  return (
    <div className="inline-flex items-center gap-2 select-none" aria-label="RotaFlow">
      <svg className={`${dims} w-auto`} viewBox="0 0 64 56" fill="none" aria-hidden="true">
        <path
          d="M12 46C18 28 32 16 54 13C40 18 28 28 22 46H12Z"
          fill="#F28C38"
        />
        <path
          d="M17 46C22 30 33 20 50 15"
          stroke="#FFFFFF"
          strokeWidth="2.2"
          strokeLinecap="round"
          strokeDasharray="4 4"
        />
        <path
          d="M22 10H44C52 10 57 15 57 22C57 28 53 33 47 35L56 46H45L37 36H31L26 46H17L22 10ZM33 28H43C47 28 49 26 49 22C49 18 47 16 43 16H29L27 28H33Z"
          fill={variant === 'light' ? '#FFFFFF' : '#10243A'}
        />
      </svg>
      <span className={`${textSize} font-extrabold italic tracking-tight`}>
        <span className={rotaColor}>Rota</span>
        <span className="text-orange-500">Flow</span>
      </span>
    </div>
  );
}
