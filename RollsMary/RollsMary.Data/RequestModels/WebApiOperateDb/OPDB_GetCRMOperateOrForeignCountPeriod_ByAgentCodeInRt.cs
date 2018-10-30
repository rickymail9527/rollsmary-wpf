using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetCRMOperateOrForeignCountPeriod_ByAgentCodeInRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
