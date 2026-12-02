package tn.taskflow.security;
import java.util.Date;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
@Component
public class JwtUtil {
 @Value("${taskflow.jwt.secret}") private String secret;
 @Value("${taskflow.jwt.expiration-ms}") private long expiration;
 public String generate(String userId,String email){
  return Jwts.builder().setSubject(userId).claim("email",email).setIssuedAt(new Date())
   .setExpiration(new Date(System.currentTimeMillis()+expiration))
   .signWith(SignatureAlgorithm.HS256,secret).compact();
 }
 public String getUserId(String token){return Jwts.parser().setSigningKey(secret).parseClaimsJws(token).getBody().getSubject();}
 public boolean valid(String token){
  try { Jwts.parser().setSigningKey(secret).parseClaimsJws(token); return true; }
  catch(Exception e){return false;}
 }
}
