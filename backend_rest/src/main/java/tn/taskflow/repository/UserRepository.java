package tn.taskflow.repository;
import java.util.Optional;
import org.springframework.data.mongodb.repository.MongoRepository;
import tn.taskflow.model.AppUser;
public interface UserRepository extends MongoRepository<AppUser,String> {
 Optional<AppUser> findByEmail(String email);
 boolean existsByEmail(String email);
}
