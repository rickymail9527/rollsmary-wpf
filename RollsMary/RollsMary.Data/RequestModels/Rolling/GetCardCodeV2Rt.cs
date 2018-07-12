using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetCardCodeV2Rt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public List<RollingCardCodeModel> pCardCodeXML { get; set; }

        [DataMember]
        public string pPrefix { get; set; }


    }
}



