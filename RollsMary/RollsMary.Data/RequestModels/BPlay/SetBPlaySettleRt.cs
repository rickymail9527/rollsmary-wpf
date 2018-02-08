using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {

    [DataContract]
    public class SetBPlaySettleRt : BaseRt {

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

        [DataMember]
        public Char pIsByPassMthComm;

        [DataMember]
        public bool pIsSecretPlay;
    }
}