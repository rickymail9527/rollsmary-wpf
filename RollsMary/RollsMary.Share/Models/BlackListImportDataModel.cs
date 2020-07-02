using System;
using System.Runtime.Serialization;
namespace RollsMary.Share.Models {
    public class BlackListImportDataModel {
        [DataMember]
        public string BlackListType { get; set; }

        [DataMember]
        public int BlackListCompNo { get; set; }

        [DataMember]
        public string BlackListName { get; set; }

        [DataMember]
        public string BlackListTransliterate { get; set; }

        [DataMember]
        public DateTime? BirthDate { get; set; }

        [DataMember]
        public string IDTypeName { get; set; }

        [DataMember]
        public string IDNo { get; set; }


        [DataMember]
        public DateTime? ProhibitEndDate { get; set; }

        [DataMember]
        public string Remark { get; set; }

    }
}
