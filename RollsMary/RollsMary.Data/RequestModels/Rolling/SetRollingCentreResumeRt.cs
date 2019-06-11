using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetRollingCentreResumeRt : BaseRt {

        [DataMember]
        public string pTranNo { get; set; }
        [DataMember]
        public string pBatchGuid { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }
        [DataMember]
        public string pCounter { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }



    }
}



