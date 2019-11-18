using RollsMary.Data.DataContext.OpCentralDbContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OpCentralDb {
    [DataContract]
    public class OperateTranInsertUpdateRt : BaseRt {
        [DataMember]
        public int pMainCompNo { get; set; }

        [DataMember]
        public string pUsrLineGrp { get; set; }

        [DataMember]
        public string pIsOutside { get; set; }

        [DataMember]
        public GetOperateTranDtlByRefNoOutsideBySeqNoResult pOperateTranDtl { get; set; }

        [DataMember]
        public List<GetOperateTranCompListResult> pOperateTranCompLst { get; set; }

        [DataMember]
        public List<GetOperateTranIOUListResult> pOperateTranIOULst { get; set; }

        [DataMember]
        public List<GetOperateTranCustHisResult> pOperateTranCustHisLst { get; set; }
    }
}
