using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetCiscoStatusRt : BaseRt {
        [DataMember]
        public string pInGuid { get; set; }
        [DataMember]
        public DateTime? pInDateTime { get; set; }
        [DataMember]
        public string pOutGuid { get; set; }
        [DataMember]
        public DateTime? pOutDateTime { get; set; }
        [DataMember]
        public string pAppGuid { get; set; }
        [DataMember]
        public DateTime? pAppDateTime { get; set; }
    }
}