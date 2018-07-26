using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentRemarkHisLstRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public int? pForCompNo { get; set; }

        [DataMember]
        public string pCrtDept { get; set; }

        [DataMember]
        public int? pImportance { get; set; }

        [DataMember]
        public DateTime? pExpireDatetime { get; set; }

        [DataMember]
        public string pCrtByCName { get; set; }

        [DataMember]
        public DateTime? pFUpdDt { get; set; }

        [DataMember]
        public DateTime? pTUpdDt { get; set; }


        [DataMember]
        public string pUpdByCName { get; set; }

        [DataMember]
        public string pForFunc { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pKeyWords { get; set; }

        [DataMember]
        public string pAgentStatus { get; set; }

        [DataMember]
        public char pIsIncludeSubLevel { get; set; }
    }
}