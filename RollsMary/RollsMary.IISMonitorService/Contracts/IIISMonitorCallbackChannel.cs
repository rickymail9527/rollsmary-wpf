using RollsMary.IISMonitorModel.DataContext;
using System.Collections.Generic;
using System.ServiceModel;

namespace RollsMary.IISMonitorService.Contracts {

    [ServiceContract]
    public interface IIISMonitorCallbackChannel {
        [OperationContract(IsOneWay = true)]
        void ServiceShutDown();

        [OperationContract(IsOneWay = true)]
        void UpdateAppTitle(string pAppTitle);

        [OperationContract(IsOneWay = true)]
        void UpdateIIS(List<GetIISLstResult> pLst);
    }
}