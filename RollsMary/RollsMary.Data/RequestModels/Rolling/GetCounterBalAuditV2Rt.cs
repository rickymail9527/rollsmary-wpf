using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    /// <summary>
    /// Menu:轉碼->櫃數表V2-->帳戶日結表
    /// Old Code:Wcf.QuerySP.cs-> GetCounterBalAuditV2
    /// </summary>
    [DataContract]
    public class GetCounterBalAuditV2Rt : BaseRt {
        /*
         Old Param
         * (int pCompNo, string pCageCodeIn, DateTime pDate, string pShift, string pLineGrp,
         * Int64 pUpdBy, string pCurrCode)
         */

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public System.DateTime? pDate { get; set; }

        [DataMember]
        public string pShift { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }
    }
}