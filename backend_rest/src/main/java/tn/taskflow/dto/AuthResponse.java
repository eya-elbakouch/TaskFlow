package tn.taskflow.dto;
public class AuthResponse {
 private String token; private String id; private String name; private String email;
 public AuthResponse(String t,String i,String n,String e){token=t;id=i;name=n;email=e;}
 public String getToken(){return token;} public String getId(){return id;}
 public String getName(){return name;} public String getEmail(){return email;}
}
