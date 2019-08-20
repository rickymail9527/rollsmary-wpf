using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetTeamMemberList_CreditControlRt : BaseRt {

        [DataMember]
        public long pTeamRid { get; set; }

    }
}