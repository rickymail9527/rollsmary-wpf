using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetValue_GetOpTeleBetMonitoringSMSRt : BaseRt {
        [DataMember]
        public string pOpRefNo { get; set; }
    }
}
