using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master
{

    [DataContract]
    public class SetUsrSMSTel1Rt : BaseRt
    {

        [DataMember]
        public List<GetTeamTelByRidResult> pData { get; set; }

        [DataMember]
        public int pDateCount { get; set; }
    }
}
