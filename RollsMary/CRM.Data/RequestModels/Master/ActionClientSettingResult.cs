using CRM.Data.DataContext.MasterDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class ActionClientSettingResult : BaseRt {
        
        [DataMember]
        public SetClientInfoResult pClientInfoResult { get; set; }

        [DataMember]
        public List<SetClientTravelDocInfoResult> pClientTravelDocInfoResult { get; set; }

        [DataMember]
        public List<SetPersonMemberCardResult> pPersonMemberCardResult { get; set; }

        [DataMember]
        public List<SetPersonPreferenceResult> pPersonPreferenceResult { get; set; }

        [DataMember]
        public List<SetPersonRelationshipResult> pPersonRelationshipResult { get; set; }

    }
}