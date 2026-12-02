package tn.taskflow.repository;
import java.util.List;
import org.springframework.data.mongodb.repository.MongoRepository;
import tn.taskflow.model.Task;
public interface TaskRepository extends MongoRepository<Task,String> {
 List<Task> findByUserId(String userId);
 List<Task> findByUserIdAndStatut(String userId,String statut);
 List<Task> findByUserIdAndPriorite(String userId,String priorite);
 List<Task> findByUserIdAndStatutAndPriorite(String userId,String statut,String priorite);
}
