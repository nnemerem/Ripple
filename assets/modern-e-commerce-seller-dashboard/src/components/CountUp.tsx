import { useEffect } from "react";
import { motion, useSpring, useTransform } from "framer-motion";

interface CountUpProps {
  value: number;
  format: (n: number) => string;
  className?: string;
}

/** Butter-smooth spring-animated number — animates on mount and on every change. */
export default function CountUp({ value, format, className }: CountUpProps) {
  const spring = useSpring(0, { stiffness: 62, damping: 17, mass: 0.9 });

  useEffect(() => {
    spring.set(value);
  }, [value, spring]);

  const text = useTransform(spring, (v) => format(v));

  return <motion.span className={className}>{text}</motion.span>;
}
