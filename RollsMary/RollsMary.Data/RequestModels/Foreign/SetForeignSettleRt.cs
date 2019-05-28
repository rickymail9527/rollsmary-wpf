using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class SetForeignSettleRt : BaseRt {

        [DataMember]
        public string pRefNo;

        [DataMember]
        public DateTime? pSettleDate;

        [DataMember]
        public string pIsSettle;

        [DataMember]
        public string pIsReGen;

        [DataMember]
        public string pIsDelete;

        [DataMember]
        public long pUpdBy;

        [DataMember]
        public bool pIsAdminMode;

    }
}