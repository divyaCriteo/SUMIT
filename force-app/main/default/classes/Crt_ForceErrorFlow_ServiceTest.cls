@IsTest
public class Crt_ForceErrorFlow_ServiceTest {
    @IsTest
    static void testThrowCustomFlowException() { 
        try {
            Crt_ForceErrorFlow_Service.Inputs input = new Crt_ForceErrorFlow_Service.Inputs();
            input.message = 'This is a custom exception message.';
            Crt_ForceErrorFlow_Service.throwCustomFlowException(new List<Crt_ForceErrorFlow_Service.Inputs>{input});
            System.assert(false, 'Expected exception was not thrown.');
        } catch (Crt_ForceErrorFlow_Service.CustomException ex) {
            System.assertEquals('This is a custom exception message.', ex.getMessage(), 'Custom exception message does not match.');
        }
    }
}