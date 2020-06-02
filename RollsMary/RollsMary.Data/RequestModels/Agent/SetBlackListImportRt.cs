using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetBlackListImportRt : BaseRt {

        [DataMember]
        public List<BlackListImportDataModel> pBlackListImportData { get; set; }

    }
    public class BlackListImportDataModel {
        [DataMember]
        public string BlackListName { get; set; }

        [DataMember]
        public string BlackListTransliterate { get; set; }

        [DataMember]
        public string Nationality { get; set; }

        [DataMember]
        public string IDTypeName { get; set; }

        [DataMember]
        public string IDNo { get; set; }

        [DataMember]
        public string BlackListType { get; set; }

        [DataMember]
        public int BlackListCompNo { get; set; }

        [DataMember]
        public DateTime? ProhibitEndDate { get; set; }

        [DataMember]
        public string Remark { get; set; }

        [DataMember]
        public long UpdBy { get; set; }

    }
}