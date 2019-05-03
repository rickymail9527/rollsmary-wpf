using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetShowRt : BaseListRt {
        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pVenue { get; set; }

        [DataMember]
        public DateTime? pStartDate { get; set; }

        [DataMember]
        public DateTime? pEndDate { get; set; }

        [DataMember]
        public char? pIsFullDay { get; set; }

        [DataMember]
        public string pContent { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public string pLangcd { get; set; }

    }
}
