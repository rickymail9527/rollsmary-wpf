using RollsMary.Data.DataContext.OperateDbContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;
using System;


namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class ActionOperateRt : BaseRt {
        [DataMember]
        public int pCompMainNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pIsOutside { get; set; }

        [DataMember]
        public bool pIsAync { get; set; }

        [DataMember]
        public GetOperateTranDtlResult pOperateTranDtl { get; set; }

        [DataMember]
        public List<GetOperateTranCompLstResult> pOperateTranCompLst { get; set; }

        [DataMember]
        public List<GetOperateTranIOULstResult> pOperateTranIOULst { get; set; }

        [DataMember]
        public List<GetOperateTranCustHisLstResult> pOperateTranCustHisLst { get; set; }

        [DataMember]
        public OperateTranTripModel pOperateTranTrip { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public int pDefaultMainCompNo { get; set; }

        [DataMember]
        public DateTime pCurSettleDate { get; set; }

        [DataMember]
        public char pSettleShift { get; set; }
    }

    public class OperateTranTripModel {
        [DataMember]
        public string wOperateRefNo { get; set; }
        [DataMember]
        public string wStatus { get; set; }

        [DataMember]
        public long wUpdBy { get; set; }
    }
}
