using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetServiceCounterDeptTel_ShareRt : BaseRt {
        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public string pDeptCd { get; set; }
    }
}
