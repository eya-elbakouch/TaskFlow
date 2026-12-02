package tn.taskflow.controller;
import java.util.Collections;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.*;
import tn.taskflow.dto.*;
import tn.taskflow.model.AppUser;
import tn.taskflow.repository.UserRepository;
import tn.taskflow.security.JwtUtil;
@RestController
@RequestMapping("/auth")
public class AuthController {
 private final UserRepository users; private final JwtUtil jwt; private final BCryptPasswordEncoder encoder=new BCryptPasswordEncoder();
 public AuthController(UserRepository u,JwtUtil j){users=u;jwt=j;}
 @PostMapping("/register") public ResponseEntity<?> register(@RequestBody AuthRequest r){
  if(r.getName()==null||r.getName().trim().isEmpty()||r.getEmail()==null||!r.getEmail().contains("@")||r.getPassword()==null||r.getPassword().length()<8)
   return ResponseEntity.badRequest().body(Collections.singletonMap("message","Nom, email valide et mot de passe de 8 caractères minimum requis."));
  String email=r.getEmail().trim().toLowerCase();
  if(users.existsByEmail(email)) return ResponseEntity.status(HttpStatus.CONFLICT).body(Collections.singletonMap("message","Cet email existe déjà."));
  AppUser u=new AppUser();u.setName(r.getName().trim());u.setEmail(email);u.setPassword(encoder.encode(r.getPassword()));users.save(u);
  return ResponseEntity.status(HttpStatus.CREATED).body(new AuthResponse(jwt.generate(u.getId(),u.getEmail()),u.getId(),u.getName(),u.getEmail()));
 }
 @PostMapping("/login") public ResponseEntity<?> login(@RequestBody AuthRequest r){
  if(r.getEmail()==null||r.getPassword()==null)return ResponseEntity.badRequest().body(Collections.singletonMap("message","Email et mot de passe requis."));
  AppUser u=users.findByEmail(r.getEmail().trim().toLowerCase()).orElse(null);
  if(u==null||!encoder.matches(r.getPassword(),u.getPassword()))return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Collections.singletonMap("message","Identifiants incorrects."));
  return ResponseEntity.ok(new AuthResponse(jwt.generate(u.getId(),u.getEmail()),u.getId(),u.getName(),u.getEmail()));
 }
}
