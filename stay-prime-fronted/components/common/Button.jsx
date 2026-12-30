import { Button as MTButton } from "@material-tailwind/react";
import { Loader2 } from "lucide-react";

const Button = ({
  children,
  color = "primary",
  size = "md",
  className = "",
  loading = false,
  leftIcon,
  rightIcon,
  ...props
}) => {

  const base = "font-primary rounded-md normal-case transition-all duration-200 flex items-center justify-center relative overflow-hidden";

  const colors = {
    primary: "bg-primary text-white hover:bg-primary/90 shadow-sm hover:shadow-md active:scale-[0.98] disabled:bg-gray-300 disabled:cursor-not-allowed disabled:shadow-none disabled:active:scale-100",
    secondary: "bg-secondary text-white hover:bg-secondary/90 shadow-sm hover:shadow-md active:scale-[0.98] disabled:bg-gray-300 disabled:cursor-not-allowed disabled:shadow-none disabled:active:scale-100",
    success: "bg-success text-white shadow-sm hover:shadow-md active:scale-[0.98] disabled:bg-gray-300 disabled:cursor-not-allowed",
    danger: "bg-danger text-white shadow-sm hover:shadow-md active:scale-[0.98] disabled:bg-gray-300 disabled:cursor-not-allowed",
  };

  const sizes = {
    sm: "text-xs px-3 py-1.5 h-8 min-w-[80px]",
    md: "text-sm px-5 py-2.5 h-10 min-w-[100px]",
    lg: "text-base px-8 py-3.5 h-12 min-w-[120px]",
  };

  return (
    <MTButton
      {...props}
      disabled={loading || props.disabled}
      className={`${base} ${colors[color]} ${sizes[size]} ${className}`}
    >
      {loading ? (
        <div className="flex items-center justify-center gap-2">
          <Loader2 className="animate-spin h-4 w-4" />
          <span className="opacity-90 font-medium">Processing...</span>
        </div>
      ) : (
        <span className="flex items-center justify-center gap-2">
          {leftIcon && <span className="flex items-center">{leftIcon}</span>}
          {children}
          {rightIcon && <span className="flex items-center">{rightIcon}</span>}
        </span>
      )}
    </MTButton>
  );
};

export default Button;