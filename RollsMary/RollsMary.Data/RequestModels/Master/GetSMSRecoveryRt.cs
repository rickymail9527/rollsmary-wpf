using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetSMSRecoveryRt : BaseRt {

        [DataMember]
        public List<ReferRidModel> pReferRidLst { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public DateTime? pFmDateTime { get; set; }

        [DataMember]
        public DateTime? pToDateTime { get; set; }

        [DataMember]
        public char? pIsRecovered { get; set; }

    }

    [DataContract]
    public class ReferRidModel {
        [DataMember]
        public long wReferRid { get; set; }
    }
}