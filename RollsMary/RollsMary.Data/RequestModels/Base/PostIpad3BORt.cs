using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class PostIpad3BORt : BaseRt {

        [DataMember]
        public IPAD3BOType pType { get; set; }

        [DataMember]
        public Ipad3Bo_PostAgentCardActionModel pPostAgentCardActionModel { get; set; }
        [DataMember]
        public Ipad3Bo_PostAgentPasswordActionModel pPostAgentPasswordActionModel { get; set; }
        [DataMember]
        public Ipad3Bo_PostAgentProfileActionModel pPostAgentProfileActionModel { get; set; }
        [DataMember]
        public Ipad3Bo_PostAgentRollingActionModel pPostAgentRollingActionModel { get; set; }
    }
}