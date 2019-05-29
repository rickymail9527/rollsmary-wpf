using System.ComponentModel;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share.Models;

namespace RollsMary.Settlement.Model {
    public class SettleRemarkComplexModel : ModelBase {
        public string AgentName { get; set; }
        public string RecByCName { get; set; }
        public string Remark { get; set; }
        public string CancelRemark { get; set; }
        public string AgentCodeIn { get; set; }
        public string LocationGrp { get; set; }
        public long UpdByUserRid { get; set; }
        public long? AuthByUserRID { get; set; }
        public long? SkipIVRAuthByUserRID { get; set; }
        public decimal Commission {get;set;}
        public decimal IOUExpireAmount { get; set; }
        public bool IsCentralLogin { get; set; }
        public long? CustomerRid { get; set; }
        public string YearMth { get; set; }
        public string Guid { get; set; }
    }
}
