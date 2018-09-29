using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OP_CheckOperateSettleCutOffRt : BaseRt {
        [DataMember]
        public string pGameSite { get; set; }
    }
}
