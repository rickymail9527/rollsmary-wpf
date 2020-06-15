using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetServiceCounterDeptTelRt : BaseRt {
        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public string pDeptCd { get; set; }
    }
}
