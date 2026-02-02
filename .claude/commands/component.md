---
mo-ta: Tạo React component với TypeScript và Tailwind
---

# Lệnh /component

Tạo component React sẵn sàng sử dụng với nhiều tùy chọn.

## Cách dùng

```
/component [tên component] [mô tả] [--options]
```

## Tùy chọn

| Option | Mô tả | Ví dụ |
|--------|-------|-------|
| `--simple` | Component đơn giản, không state | `/component Avatar --simple` |
| `--with-state` | Component có internal state | `/component Modal --with-state` |
| `--with-form` | Component có form (React Hook Form + Zod) | `/component FormDangKy --with-form` |
| `--with-api` | Component fetch data (TanStack Query) | `/component DanhSachSP --with-api` |
| `--with-context` | Component với Context Provider | `/component ThemeProvider --with-context` |
| `--compound` | Compound component pattern | `/component Tabs --compound` |

## Hướng dẫn

1. **Hiểu yêu cầu**: Component cần làm gì? Có state không? Fetch data không?
2. **Kiểm tra hệ thống thiết kế**: Tham khảo `.claude/docs/he-thong-thiet-ke.md`
3. **Chọn option phù hợp**: Dựa vào độ phức tạp
4. **Tạo component** theo tiêu chuẩn từ `@agent-code`

---

## Mẫu Theo Từng Option

### --simple (Stateless)

```typescript
// src/components/ui/Avatar.tsx
import { cn } from '@/lib/utils';

interface AvatarProps {
  src: string;
  alt: string;
  size?: 'sm' | 'md' | 'lg';
  className?: string;
}

export function Avatar({ 
  src, 
  alt, 
  size = 'md', 
  className 
}: AvatarProps) {
  const sizes = {
    sm: 'w-8 h-8',
    md: 'w-10 h-10',
    lg: 'w-14 h-14',
  };

  return (
    <img
      src={src}
      alt={alt}
      className={cn(
        'rounded-full object-cover',
        sizes[size],
        className
      )}
    />
  );
}
```

### --with-state

```typescript
// src/components/ui/Modal.tsx
import { useState, useEffect } from 'react';
import { cn } from '@/lib/utils';

interface ModalProps {
  isOpen: boolean;
  onClose: () => void;
  title: string;
  children: React.ReactNode;
}

export function Modal({ isOpen, onClose, title, children }: ModalProps) {
  // Đóng khi nhấn Escape
  useEffect(() => {
    const handleEscape = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    
    if (isOpen) {
      document.addEventListener('keydown', handleEscape);
      document.body.style.overflow = 'hidden';
    }
    
    return () => {
      document.removeEventListener('keydown', handleEscape);
      document.body.style.overflow = 'unset';
    };
  }, [isOpen, onClose]);

  if (!isOpen) return null;

  return (
    <div 
      className="fixed inset-0 z-50 flex items-center justify-center"
      role="dialog"
      aria-modal="true"
      aria-labelledby="modal-title"
    >
      {/* Backdrop */}
      <div 
        className="absolute inset-0 bg-black/50" 
        onClick={onClose}
        aria-hidden="true"
      />
      
      {/* Content */}
      <div className="relative bg-white rounded-lg p-6 max-w-md w-full mx-4">
        <h2 id="modal-title" className="text-xl font-semibold mb-4">
          {title}
        </h2>
        {children}
      </div>
    </div>
  );
}
```

### --with-form

```typescript
// src/components/forms/FormDangKy.tsx
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';

const schema = z.object({
  email: z.string().email('Email không hợp lệ'),
  matKhau: z.string().min(8, 'Tối thiểu 8 ký tự'),
  xacNhanMatKhau: z.string(),
}).refine(data => data.matKhau === data.xacNhanMatKhau, {
  message: 'Mật khẩu không khớp',
  path: ['xacNhanMatKhau'],
});

type FormData = z.infer<typeof schema>;

interface FormDangKyProps {
  onSuccess: (data: FormData) => void;
}

export function FormDangKy({ onSuccess }: FormDangKyProps) {
  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<FormData>({
    resolver: zodResolver(schema),
  });

  return (
    <form onSubmit={handleSubmit(onSuccess)} className="space-y-4">
      <div>
        <label htmlFor="email" className="block text-sm font-medium mb-1">
          Email
        </label>
        <input
          id="email"
          type="email"
          {...register('email')}
          className="w-full px-3 py-2 border rounded-lg focus:ring-2 focus:ring-blue-500"
          aria-invalid={errors.email ? 'true' : 'false'}
        />
        {errors.email && (
          <p className="mt-1 text-sm text-red-600" role="alert">
            {errors.email.message}
          </p>
        )}
      </div>

      {/* Các field khác tương tự... */}

      <button
        type="submit"
        disabled={isSubmitting}
        className="w-full py-2 px-4 bg-blue-600 text-white rounded-lg 
                   hover:bg-blue-700 disabled:opacity-50"
      >
        {isSubmitting ? 'Đang xử lý...' : 'Đăng ký'}
      </button>
    </form>
  );
}
```

### --with-api

```typescript
// src/components/features/DanhSachSanPham.tsx
import { useQuery } from '@tanstack/react-query';

interface SanPham {
  id: string;
  ten: string;
  gia: number;
}

async function fetchSanPham(): Promise<SanPham[]> {
  const res = await fetch('/api/san-pham');
  if (!res.ok) throw new Error('Không thể tải dữ liệu');
  return res.json();
}

export function DanhSachSanPham() {
  const { data, isLoading, error, refetch } = useQuery({
    queryKey: ['san-pham'],
    queryFn: fetchSanPham,
  });

  // Loading state
  if (isLoading) {
    return (
      <div className="animate-pulse space-y-4">
        {[...Array(3)].map((_, i) => (
          <div key={i} className="h-20 bg-gray-200 rounded-lg" />
        ))}
      </div>
    );
  }

  // Error state
  if (error) {
    return (
      <div className="text-center py-8">
        <p className="text-red-600 mb-4">Đã xảy ra lỗi</p>
        <button
          onClick={() => refetch()}
          className="px-4 py-2 bg-blue-600 text-white rounded-lg"
        >
          Thử lại
        </button>
      </div>
    );
  }

  // Empty state
  if (!data?.length) {
    return (
      <div className="text-center py-8 text-gray-500">
        Chưa có sản phẩm nào
      </div>
    );
  }

  // Success state
  return (
    <ul className="space-y-4">
      {data.map(sp => (
        <li key={sp.id} className="p-4 border rounded-lg">
          <h3 className="font-medium">{sp.ten}</h3>
          <p className="text-gray-600">{sp.gia.toLocaleString('vi-VN')}đ</p>
        </li>
      ))}
    </ul>
  );
}
```

---

## Kiểm tra Chất lượng

Component được tạo cần có:

### Bắt buộc
- [ ] Interface cho props với JSDoc comments
- [ ] Giá trị mặc định khi phù hợp
- [ ] Styling với Tailwind CSS
- [ ] Kiểu đúng cho event handlers

### Accessibility (a11y)
- [ ] `role` attribute khi cần
- [ ] `aria-*` attributes (aria-label, aria-describedby...)
- [ ] Keyboard navigation (tabIndex, onKeyDown)
- [ ] Focus management

### States
- [ ] Loading state (skeleton/spinner)
- [ ] Error state (message + retry)
- [ ] Empty state
- [ ] Disabled state

### Responsive
- [ ] Mobile-first approach
- [ ] Breakpoints hợp lý (sm, md, lg)

---

## Ví dụ Sử dụng

```
/component TheNguoiDung hiển thị thông tin với avatar, tên, và vai trò --simple

/component FormLienHe với các field tên, email, tin nhắn --with-form

/component BangDuLieu hiển thị danh sách users từ API --with-api

/component Accordion có thể mở/đóng từng section --compound
```
