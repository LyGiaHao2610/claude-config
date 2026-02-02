# Mẫu React Patterns

## Tổng Quan

Tập hợp các patterns React phổ biến và best practices cho frontend development.

---

## 1. Component Patterns

### 1.1 Compound Components

Cho phép components con chia sẻ state với parent.

```tsx
// Sử dụng
<Select>
  <Select.Trigger>Chọn...</Select.Trigger>
  <Select.Options>
    <Select.Option value="1">Option 1</Select.Option>
    <Select.Option value="2">Option 2</Select.Option>
  </Select.Options>
</Select>

// Implementation
const SelectContext = createContext<SelectContextType | null>(null);

function Select({ children, value, onChange }: SelectProps) {
  const [isOpen, setIsOpen] = useState(false);
  
  return (
    <SelectContext.Provider value={{ value, onChange, isOpen, setIsOpen }}>
      <div className="relative">{children}</div>
    </SelectContext.Provider>
  );
}

Select.Trigger = function Trigger({ children }: { children: ReactNode }) {
  const ctx = useContext(SelectContext);
  return (
    <button onClick={() => ctx?.setIsOpen(!ctx.isOpen)}>
      {children}
    </button>
  );
};

Select.Options = function Options({ children }: { children: ReactNode }) {
  const ctx = useContext(SelectContext);
  if (!ctx?.isOpen) return null;
  return <div className="absolute mt-1">{children}</div>;
};

Select.Option = function Option({ value, children }: OptionProps) {
  const ctx = useContext(SelectContext);
  return (
    <button
      onClick={() => {
        ctx?.onChange(value);
        ctx?.setIsOpen(false);
      }}
      className={ctx?.value === value ? 'bg-blue-100' : ''}
    >
      {children}
    </button>
  );
};
```

### 1.2 Render Props

Chia sẻ logic qua function as child.

```tsx
interface MouseTrackerProps {
  children: (position: { x: number; y: number }) => ReactNode;
}

function MouseTracker({ children }: MouseTrackerProps) {
  const [position, setPosition] = useState({ x: 0, y: 0 });

  useEffect(() => {
    const handleMove = (e: MouseEvent) => {
      setPosition({ x: e.clientX, y: e.clientY });
    };
    window.addEventListener('mousemove', handleMove);
    return () => window.removeEventListener('mousemove', handleMove);
  }, []);

  return <>{children(position)}</>;
}

// Sử dụng
<MouseTracker>
  {({ x, y }) => <div>Mouse: {x}, {y}</div>}
</MouseTracker>
```

### 1.3 Higher-Order Components (HOC)

Wrap component để thêm chức năng.

```tsx
function withAuth<P extends object>(Component: ComponentType<P>) {
  return function AuthenticatedComponent(props: P) {
    const { user, isLoading } = useAuth();

    if (isLoading) return <Loading />;
    if (!user) return <Navigate to="/login" />;

    return <Component {...props} />;
  };
}

// Sử dụng
const ProtectedDashboard = withAuth(Dashboard);
```

---

## 2. State Patterns

### 2.1 useReducer cho Complex State

```tsx
type State = {
  items: Item[];
  loading: boolean;
  error: string | null;
};

type Action =
  | { type: 'FETCH_START' }
  | { type: 'FETCH_SUCCESS'; payload: Item[] }
  | { type: 'FETCH_ERROR'; payload: string }
  | { type: 'ADD_ITEM'; payload: Item }
  | { type: 'REMOVE_ITEM'; payload: string };

function reducer(state: State, action: Action): State {
  switch (action.type) {
    case 'FETCH_START':
      return { ...state, loading: true, error: null };
    case 'FETCH_SUCCESS':
      return { ...state, loading: false, items: action.payload };
    case 'FETCH_ERROR':
      return { ...state, loading: false, error: action.payload };
    case 'ADD_ITEM':
      return { ...state, items: [...state.items, action.payload] };
    case 'REMOVE_ITEM':
      return { ...state, items: state.items.filter(i => i.id !== action.payload) };
    default:
      return state;
  }
}

// Sử dụng
const [state, dispatch] = useReducer(reducer, initialState);
dispatch({ type: 'ADD_ITEM', payload: newItem });
```

### 2.2 Custom Hook cho Reusable Logic

```tsx
function useLocalStorage<T>(key: string, initialValue: T) {
  const [storedValue, setStoredValue] = useState<T>(() => {
    try {
      const item = window.localStorage.getItem(key);
      return item ? JSON.parse(item) : initialValue;
    } catch {
      return initialValue;
    }
  });

  const setValue = (value: T | ((val: T) => T)) => {
    try {
      const valueToStore = value instanceof Function ? value(storedValue) : value;
      setStoredValue(valueToStore);
      window.localStorage.setItem(key, JSON.stringify(valueToStore));
    } catch (error) {
      console.error(error);
    }
  };

  return [storedValue, setValue] as const;
}

// Sử dụng
const [theme, setTheme] = useLocalStorage('theme', 'light');
```

---

## 3. Data Fetching Patterns

### 3.1 useFetch Hook

```tsx
interface UseFetchResult<T> {
  data: T | null;
  loading: boolean;
  error: Error | null;
  refetch: () => void;
}

function useFetch<T>(url: string): UseFetchResult<T> {
  const [data, setData] = useState<T | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<Error | null>(null);

  const fetchData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const response = await fetch(url);
      if (!response.ok) throw new Error('Network response was not ok');
      const json = await response.json();
      setData(json);
    } catch (err) {
      setError(err instanceof Error ? err : new Error('Unknown error'));
    } finally {
      setLoading(false);
    }
  }, [url]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  return { data, loading, error, refetch: fetchData };
}
```

### 3.2 Optimistic Updates

```tsx
function useOptimisticUpdate<T>(
  items: T[],
  updateFn: (item: T) => Promise<T>
) {
  const [optimisticItems, setOptimisticItems] = useState(items);

  const optimisticUpdate = async (item: T, optimisticValue: T) => {
    // 1. Lưu state cũ
    const previousItems = optimisticItems;
    
    // 2. Update UI ngay lập tức
    setOptimisticItems(prev => 
      prev.map(i => i.id === item.id ? optimisticValue : i)
    );

    try {
      // 3. Gọi API
      await updateFn(optimisticValue);
    } catch {
      // 4. Rollback nếu lỗi
      setOptimisticItems(previousItems);
    }
  };

  return { items: optimisticItems, optimisticUpdate };
}
```

---

## 4. Performance Patterns

### 4.1 Memoization

```tsx
// Memo component - chỉ re-render khi props thay đổi
const ExpensiveList = memo(function ExpensiveList({ items }: Props) {
  return (
    <ul>
      {items.map(item => (
        <li key={item.id}>{item.name}</li>
      ))}
    </ul>
  );
});

// useMemo - cache computed values
const sortedItems = useMemo(() => {
  return [...items].sort((a, b) => a.name.localeCompare(b.name));
}, [items]);

// useCallback - cache functions
const handleClick = useCallback((id: string) => {
  setSelectedId(id);
}, []);
```

### 4.2 Lazy Loading

```tsx
// Lazy load components
const Dashboard = lazy(() => import('./pages/Dashboard'));
const Settings = lazy(() => import('./pages/Settings'));

function App() {
  return (
    <Suspense fallback={<Loading />}>
      <Routes>
        <Route path="/dashboard" element={<Dashboard />} />
        <Route path="/settings" element={<Settings />} />
      </Routes>
    </Suspense>
  );
}
```

### 4.3 Virtualization

```tsx
// Dùng react-window cho danh sách dài
import { FixedSizeList } from 'react-window';

function VirtualList({ items }: { items: Item[] }) {
  const Row = ({ index, style }: { index: number; style: CSSProperties }) => (
    <div style={style}>{items[index].name}</div>
  );

  return (
    <FixedSizeList
      height={400}
      itemCount={items.length}
      itemSize={50}
      width="100%"
    >
      {Row}
    </FixedSizeList>
  );
}
```

---

## 5. Error Handling

### 5.1 Error Boundary

```tsx
interface ErrorBoundaryState {
  hasError: boolean;
  error: Error | null;
}

class ErrorBoundary extends Component<PropsWithChildren, ErrorBoundaryState> {
  state: ErrorBoundaryState = { hasError: false, error: null };

  static getDerivedStateFromError(error: Error) {
    return { hasError: true, error };
  }

  componentDidCatch(error: Error, errorInfo: ErrorInfo) {
    console.error('Error caught:', error, errorInfo);
    // Gửi về error tracking service
  }

  render() {
    if (this.state.hasError) {
      return (
        <div className="error-fallback">
          <h2>Đã xảy ra lỗi</h2>
          <button onClick={() => this.setState({ hasError: false })}>
            Thử lại
          </button>
        </div>
      );
    }

    return this.props.children;
  }
}
```

---

## Checklist Khi Viết Component

```markdown
□ Props được định nghĩa interface rõ ràng
□ Có default values cho optional props
□ Loading state được xử lý
□ Error state được xử lý
□ Empty state được xử lý
□ Memoization khi cần thiết
□ Cleanup trong useEffect
□ Accessible (aria-*, role, tabIndex)
□ Responsive
```

---

*Cập nhật: Tháng 1, 2026*

