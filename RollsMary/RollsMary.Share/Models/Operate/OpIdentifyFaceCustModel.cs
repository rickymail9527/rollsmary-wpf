using System;
using System.Runtime.Serialization;

namespace RollsMary.Share.Models.Operate {
    /// <summary>
    /// 識別出的客人信息
    /// 與PersonIdentity對應
    /// wFaceGroupGuid = PersonIdentity.person_guid 
    /// wRefNo = PersonIdentity.name
    /// </summary>
    [DataContract]
    public class OpIdentifyFaceCustModel {
        /// <summary>
        /// wFaceGroupGuid = PersonIdentity.person_guid  
        /// </summary>
        [DataMember]
        public Guid? wFaceGroupGuid { get; set; }
        /// <summary>
        ///wRefNo = PersonIdentity.name
        /// </summary>
        [DataMember]
        public string wRefNo { get; set; }

        /// <summary>
        /// 客人RID
        /// </summary>
        [DataMember]
        public long wCustomerRID { get; set; }

        [DataMember]
        public string wCustCName { get; set; }

        [DataMember]
        public string wCustNickName { get; set; }
        /// <summary>
        /// 對應eOperateTran.RowID，可以根據此RowID，
        /// 從eDocument找出圖片
        /// </summary>
        [DataMember]
        public long wOperateTranRID { get; set; }

        [DataMember]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        public string wAgentCode { get; set; }

        [DataMember]
        public string wAgentCode_Display { get; set; }
        [DataMember]
        public string wAgentCName { get; set; }
        [DataMember]
        public bool wIsSelected { get; set; }

        [DataMember]
        public char? wIsBlackList { get; set; }
        [DataMember]
        public string wBlackListRemark { get; set; }

        [DataMember]
        public string wIsSimilarCust { get; set; }
        [DataMember]
        public long wCustMappingRowID { get; set; }

    }
}
