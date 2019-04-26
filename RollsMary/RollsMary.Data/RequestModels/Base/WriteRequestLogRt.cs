using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class WriteRequestLogRt : BaseRt {

        [DataMember]
        public string pDBName { get; set; }
        [DataMember]
        public string pIISName { get; set; }
        [DataMember]
        public int pThreadID { get; set; }
        [DataMember]
        public string pType { get; set; }
        [DataMember]
        public string pModuleName { get; set; }
        [DataMember]
        public string pOperateName { get; set; }
        [DataMember]
        public string pParams { get; set; }
        [DataMember]
        public long pDataLength { get; set; }
        [DataMember]
        public TimeSpan pTimeSpent { get; set; }
        public string pTraceID { get; set; }
        public string pIP { get; set; }
        public DateTime pClientRtDt { get; set; }
        public string pTraceRemark { get; set; }
    }
}