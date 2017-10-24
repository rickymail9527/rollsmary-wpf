using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class SetForeignSettleV2Rt : BaseRt {

        [DataMember]
        public string pRefNo;

        [DataMember]
        public long pRowID;

        [DataMember]
        public DateTime? pSettleDate;

        [DataMember]
        public string pIsPreview;

        [DataMember]
        public string pIsDelete;

        [DataMember]
        public long pUpdBy;

        [DataMember]
        public bool pIsAdminMode;

        [DataMember]
        public string pStatus;
    }
}