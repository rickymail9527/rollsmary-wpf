using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetBlackListImportRt : BaseRt {

        [DataMember]
        public bool pIsPreview { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
        [DataMember]
        public int pTotalClearData { get; set; }

        [DataMember]
        public DateTime? pClearDataMaxDateTime { get; set; }

        [DataMember]
        public List<BlackListImportDataModel> pBlackListImportData { get; set; }

    }
}