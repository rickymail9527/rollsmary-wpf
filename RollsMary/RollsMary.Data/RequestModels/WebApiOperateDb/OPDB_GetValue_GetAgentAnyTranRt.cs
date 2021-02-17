using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetValue_GetAgentAnyTranRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
