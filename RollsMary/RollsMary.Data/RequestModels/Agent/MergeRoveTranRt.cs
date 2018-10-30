using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class MergeRoveTranRt : BaseRt {

        [DataMember]
        public long pMasterRowID { get; set; }

        [DataMember]
        public string pToMergeRowIDs { get; set; }

        [DataMember]
        public int pMainCompNo { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

    }
}