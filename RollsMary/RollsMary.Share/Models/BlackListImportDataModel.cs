using System.Runtime.Serialization;
namespace RollsMary.Share.Models {
    public class BlackListImportDataModel {
        [DataMember]
        public string BlackListTypeName { get; set; }

        [DataMember]
        public string BlackListCompName { get; set; }

        [DataMember]
        public string BlackListName { get; set; }

        [DataMember]
        public string BlackListTransliterate { get; set; }

        [DataMember]
        public string BirthDateStr { get; set; }

        [DataMember]
        public string IDTypeName { get; set; }

        [DataMember]
        public string IDNo { get; set; }


        [DataMember]
        public string ProhibitEndDateStr { get; set; }

        [DataMember]
        public string Remark { get; set; }

    }
}
