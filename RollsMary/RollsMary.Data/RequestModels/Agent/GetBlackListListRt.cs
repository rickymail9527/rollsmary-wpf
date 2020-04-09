using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetBlackListListRt : BaseListRt {

        [DataMember]
        public string pBlackListName { get; set; }

        [DataMember]
        public string pBlackListTransliterate { get; set; }

        [DataMember]
        public string pNationality { get; set; }

        [DataMember]
        public DateTime? pBeginBirthDate { get; set; }

        [DataMember]
        public DateTime? pEndBirthDate { get; set; }

        [DataMember]
        public string pIDTypeName { get; set; }

        [DataMember]
        public string pIDNo { get; set; }

        [DataMember]
        public string pBlackListType { get; set; }


        [DataMember]
        public DateTime? pProhibitBeginDate { get; set; }

        [DataMember]
        public DateTime? pProhibitEndDate { get; set; }

        [DataMember]
        public string pRecStatus { get; set; }

    }
}
