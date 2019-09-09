using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetIOUTran_RptAustRt : BaseRt {

        [DataMember]
        public long RowID { get; set; }

        [DataMember]
        public string pIsEnablePrintContractNo { get; set; }
    }
}