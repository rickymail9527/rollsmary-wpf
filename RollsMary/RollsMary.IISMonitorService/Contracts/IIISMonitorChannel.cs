using System.ServiceModel;

namespace RollsMary.IISMonitorService.Contracts {

    [ServiceContract(SessionMode = SessionMode.Required, CallbackContract = typeof(IIISMonitorCallbackChannel))]
    public interface IIISMonitorChannel {
        [OperationContract(IsOneWay = true)]
        void Connect();

        [OperationContract(IsOneWay = false)]
        void DoRetry(long? pRowID);
    }
}