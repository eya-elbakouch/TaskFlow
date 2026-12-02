package tn.taskflow.model;
import java.time.LocalDate;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;
@Document(collection="taches")
public class Task {
 @Id private String id;
 private String userId;
 private String titre;
 private String description;
 private String priorite;
 private String statut;
 private LocalDate dateEcheance;
 private LocalDate createdAt;
 public String getId(){return id;} public void setId(String v){id=v;}
 public String getUserId(){return userId;} public void setUserId(String v){userId=v;}
 public String getTitre(){return titre;} public void setTitre(String v){titre=v;}
 public String getDescription(){return description;} public void setDescription(String v){description=v;}
 public String getPriorite(){return priorite;} public void setPriorite(String v){priorite=v;}
 public String getStatut(){return statut;} public void setStatut(String v){statut=v;}
 public LocalDate getDateEcheance(){return dateEcheance;} public void setDateEcheance(LocalDate v){dateEcheance=v;}
 public LocalDate getCreatedAt(){return createdAt;} public void setCreatedAt(LocalDate v){createdAt=v;}
}
