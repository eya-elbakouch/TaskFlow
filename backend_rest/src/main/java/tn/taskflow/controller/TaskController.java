package tn.taskflow.controller;
import java.time.LocalDate;
import java.util.*;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import tn.taskflow.model.Task;
import tn.taskflow.repository.TaskRepository;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
@RestController
@SecurityRequirement(name="bearerAuth")
@RequestMapping("/taches")
public class TaskController {
 private final TaskRepository repo;
 public TaskController(TaskRepository r){repo=r;}
 private String owner(String id){return id==null?"":id;}
 @GetMapping public ResponseEntity<?> all(@RequestAttribute(value="userId",required=false) String uid,
  @RequestParam(required=false) String statut,@RequestParam(required=false) String priorite){
  if(uid==null)return unauthorized();
  List<Task> list;
  if(statut!=null&&!statut.isEmpty()&&priorite!=null&&!priorite.isEmpty())list=repo.findByUserIdAndStatutAndPriorite(uid,statut.toUpperCase(),priorite.toUpperCase());
  else if(statut!=null&&!statut.isEmpty())list=repo.findByUserIdAndStatut(uid,statut.toUpperCase());
  else if(priorite!=null&&!priorite.isEmpty())list=repo.findByUserIdAndPriorite(uid,priorite.toUpperCase());
  else list=repo.findByUserId(uid);
  return ResponseEntity.ok(list);
 }
 @PostMapping public ResponseEntity<?> create(@RequestAttribute(value="userId",required=false) String uid,@RequestBody Task t){
  if(uid==null)return unauthorized();
  if(t.getTitre()==null||t.getTitre().trim().isEmpty()||t.getDateEcheance()==null)return ResponseEntity.badRequest().body(msg("Titre et date d'échéance requis."));
  if(!validPriority(t.getPriorite()))return ResponseEntity.badRequest().body(msg("Priorité invalide."));
  t.setId(null);t.setUserId(uid);t.setTitre(t.getTitre().trim());t.setPriorite(t.getPriorite().toUpperCase());t.setStatut("EN_ATTENTE");t.setCreatedAt(LocalDate.now());
  return ResponseEntity.status(HttpStatus.CREATED).body(repo.save(t));
 }
 @PutMapping("/{id}") public ResponseEntity<?> update(@PathVariable String id,@RequestAttribute(value="userId",required=false) String uid,@RequestBody Task input){
  if(uid==null)return unauthorized();
  Task t=repo.findById(id).orElse(null);if(t==null||!uid.equals(t.getUserId()))return ResponseEntity.notFound().build();
  if(input.getTitre()==null||input.getTitre().trim().isEmpty()||input.getDateEcheance()==null||!validPriority(input.getPriorite()))return ResponseEntity.badRequest().body(msg("Données de tâche invalides."));
  t.setTitre(input.getTitre().trim());t.setDescription(input.getDescription());t.setPriorite(input.getPriorite().toUpperCase());t.setDateEcheance(input.getDateEcheance());
  return ResponseEntity.ok(repo.save(t));
 }
 @PatchMapping("/{id}") public ResponseEntity<?> complete(@PathVariable String id,@RequestAttribute(value="userId",required=false) String uid){
  if(uid==null)return unauthorized();Task t=repo.findById(id).orElse(null);
  if(t==null||!uid.equals(t.getUserId()))return ResponseEntity.notFound().build();
  t.setStatut("TERMINEE");return ResponseEntity.ok(repo.save(t));
 }
 @DeleteMapping("/{id}") public ResponseEntity<?> delete(@PathVariable String id,@RequestAttribute(value="userId",required=false) String uid){
  if(uid==null)return unauthorized();Task t=repo.findById(id).orElse(null);
  if(t==null||!uid.equals(t.getUserId()))return ResponseEntity.notFound().build();
  repo.delete(t);return ResponseEntity.noContent().build();
 }
 private boolean validPriority(String p){return p!=null&&Arrays.asList("HAUTE","MOYENNE","BASSE").contains(p.toUpperCase());}
 private ResponseEntity<Map<String,String>> unauthorized(){return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(msg("Jeton absent ou invalide."));}
 private Map<String,String> msg(String m){return Collections.singletonMap("message",m);}
}
