public class Crt_Common_Job_Status {

    public enum Status {
        Running,
        Finished,
        Error
    }
    
    public interface Crt_Common_Job_Status_Reporter {
        void endTaskRun(Status status);

        String getCurrentTaskRunID();
    }
}