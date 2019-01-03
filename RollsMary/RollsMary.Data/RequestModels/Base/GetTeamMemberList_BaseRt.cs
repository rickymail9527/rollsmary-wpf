using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetTeamMemberList_BaseRt : BaseRt {

        [DataMember]
        public long pTeamRid { get; set; }

    }
}