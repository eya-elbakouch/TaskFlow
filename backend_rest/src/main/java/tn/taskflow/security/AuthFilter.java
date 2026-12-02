package tn.taskflow.security;
import java.io.IOException;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
@Component
public class AuthFilter extends OncePerRequestFilter {
 private final JwtUtil jwt;
 public AuthFilter(JwtUtil jwt){this.jwt=jwt;}
 @Override protected void doFilterInternal(HttpServletRequest req,HttpServletResponse res,FilterChain chain)
  throws ServletException,IOException {
  String h=req.getHeader("Authorization");
  if(h!=null && h.startsWith("Bearer ")){
   String token=h.substring(7);
   if(jwt.valid(token)){req.setAttribute("userId",jwt.getUserId(token));}
  }
  chain.doFilter(req,res);
 }
}
