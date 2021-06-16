using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class GetTargetRollingRt : BaseListRt {
    
        [DataMember]
        public string pYearMth { get; set; }
    }
}
