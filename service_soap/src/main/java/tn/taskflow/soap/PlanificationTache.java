package tn.taskflow.soap;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import javax.jws.WebMethod;
import javax.jws.WebService;
@WebService(serviceName="PlanificationTacheService", targetNamespace="http://soap.taskflow.tn/")
public class PlanificationTache {
 @WebMethod
 public long joursRestants(String dateEcheance) {
  try { return ChronoUnit.DAYS.between(LocalDate.now(),LocalDate.parse(dateEcheance)); }
  catch(Exception e){ throw new IllegalArgumentException("Date invalide. Format attendu : yyyy-MM-dd"); }
 }
 @WebMethod
 public String niveauUrgence(String priorite,String dateEcheance) {
  long jours=joursRestants(dateEcheance);
  String p=priorite==null?"":priorite.trim().toUpperCase();
  if(jours<0)return "En retard : échéance dépassée de "+Math.abs(jours)+" jour(s).";
  if("HAUTE".equals(p)&&jours<=2)return "Urgent : il reste "+jours+" jour(s).";
  if("MOYENNE".equals(p)&&jours<=3)return "Attention : il reste "+jours+" jour(s).";
  if("HAUTE".equals(p))return "Priorité haute : il reste "+jours+" jour(s).";
  if("MOYENNE".equals(p))return "Priorité moyenne : il reste "+jours+" jour(s).";
  if("BASSE".equals(p))return "Faible urgence : il reste "+jours+" jour(s).";
  throw new IllegalArgumentException("Priorité invalide : HAUTE, MOYENNE ou BASSE.");
 }
}
