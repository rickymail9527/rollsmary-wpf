using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentListRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pShowLevel { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pStype { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pTel { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pNickName { get; set; }

        #region Filters in 戶口列表

        [DataMember]
        public int pSearchAgentLevel { get; set; }

        [DataMember]
        public string pAgentType { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public DateTime? pBeginCreateDate { get; set; }

        [DataMember]
        public DateTime? pEndCreateDate { get; set; }

        [DataMember]
        public DateTime? pBeginBirthDate { get; set; }

        [DataMember]
        public DateTime? pEndBirthDate { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pIDNo { get; set; }

        #endregion Filters in 戶口列表
    }
}