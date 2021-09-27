using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class CallModifyBenefitsRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pId { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public long pUsrRID { get; set; }

        [DataMember]
        public string pRemark { get; set; }
    }
}
