using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {

    [DataContract]
    public abstract class BaseSMSRt {

        [DataMember]
        public int? bMainCompNo { get; set; }

        [DataMember]
        public string bCageCodeIn { get; set; }

        [DataMember]
        public string bUsrId { get; set; }

        [DataMember]
        public string bToken { get; set; }

        [DataMember]
        public string bIp { get; set; }

        /// <summary>
        /// Deplay time(milliSencods)
        /// </summary>
        [DataMember]
        public int bDelayTime { get; set; }

        [DataMember]
        public char? bActionType { get; set; }

        [DataMember]
        public string bNonceToken { get; set; }

        [DataMember]
        public string bUserLineGrp { get; set; }

        [DataMember]
        public string bFromIPadUserId { get; set; }

        //------------------------------------------------

        [DataMember]
        public string bLang { get; set; }

        [DataMember]
        public string bTemplateType { get; set; }

        [DataMember]
        public int bRecipientType { get; set; }

        [DataMember]
        public string bLineGrpCompCName { get; set; }

        /// <summary>
        /// RollsMary 3.5
        /// Used to identify offline mode
        /// </summary>
        [DataMember]
        public bool bIsOffline { get; set; }
    }
}