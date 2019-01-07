using RollsMary.Data.DataContext.AgentContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetBTM_Api_EmptyCardRp : BaseListRp {
        [DataMember]
        public BTMApiResponseObj wData { get; set; }       
    }
}