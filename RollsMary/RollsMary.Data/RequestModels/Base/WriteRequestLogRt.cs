using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class WriteRequestLogRt : BaseRt {

        [DataMember]
        public string pIISName { get; set; }
        [DataMember]
        public int pTheadID { get; set; }
        [DataMember]
        public string pType { get; set; }
        [DataMember]
        public string pOperateName { get; set; }
        [DataMember]
        public string pParams { get; set; }
        [DataMember]
        public TimeSpan pTimeSpent { get; set; }
    }
}