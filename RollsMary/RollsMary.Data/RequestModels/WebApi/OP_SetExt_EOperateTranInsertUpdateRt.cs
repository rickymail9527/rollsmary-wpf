using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OP_SetExt_EOperateTranInsertUpdateRt : BaseRt {
        [DataMember]
        public string pOperateSite { get; set; }

        [DataMember]
        public decimal? pOperateSiteTax { get; set; }

        [DataMember]
        public string pUserLineGrp { get; set; }

        [DataMember]
        public string pGameSite { get; set; }

        [DataMember]
        public long? pLocationGrpRid { get; set; }
    }
}
