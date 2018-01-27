using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master { 
    [DataContract]
    public class SetTeamTargetSetRt : BaseRt {
    [DataMember]
        public List<GetTeamTargetSetResult> pLst { get; set; }
    }
}
