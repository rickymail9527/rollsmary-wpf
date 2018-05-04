using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentContactRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pDeptRid { get; set; }

        [DataMember]
        public long pTeamRid { get; set; }

        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pContactMethod { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public DateTime? pFmDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public int? pPageSize { get; set; }
        [DataMember]
        public int? pPageNum { get; set; }
    }
}