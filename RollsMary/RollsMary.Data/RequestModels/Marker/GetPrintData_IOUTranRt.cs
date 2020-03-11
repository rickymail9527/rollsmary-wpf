using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetPrintData_IOUTranRt : BaseRt {

        [DataMember]
        public long pRowId{ get; set; }

        [DataMember]
        public string pIsEnablePrintContractNo { get; set; }

        [DataMember]
        public bool pIsIOURefNo_AutoGen { get; set; }

        [DataMember]
        public string pExtLineGrp { get; set; }

    }
}