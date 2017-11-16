using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetActionRemoteOperationRt : BaseRt {

        [DataMember]
        public long wUpdateUserRid { get; set; }

        [DataMember]
        public char wStatus { get; set; }

        [DataMember]
        public DateTime wUpdDt { get; set; }

        [DataMember]
        public long wRowID { get; set; }
    }
}