using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class GetJunketLstRt: BaseListRt {
        [DataMember]
        public string pJunketCode { get; set; }

        [DataMember]
        public string pCName { get; set; }
    }
}
