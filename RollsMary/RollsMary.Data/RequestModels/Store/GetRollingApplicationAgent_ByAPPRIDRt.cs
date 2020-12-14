using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetRollingApplicationAgent_ByAPPRIDRt : BaseRt {

        [DataMember]
        public long pAPPRID { get; set; }
    }
}