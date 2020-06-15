using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetSMSHistoryRt : BaseRt {
        [DataMember]
        public long? pReferRowID { get; set; }

        [DataMember]
        public string pSMSType { get; set; }
    }
}
