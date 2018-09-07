using RollsMary.Data.DataContext.PlaceContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class SetAgentRt : BaseRt {

        [DataMember]
        public List<GetAgent_ByKeyResult> pAgentLstData { get; set; }

        [DataMember]
        public List<GetUsrSMSTel_ByUserResult> pUsrSMSTelData { get; set; }

        [DataMember]
        public List<GetUsrSMSGroupSetResult> pUsrSMSGroupSetData { get; set; }
    }
}
