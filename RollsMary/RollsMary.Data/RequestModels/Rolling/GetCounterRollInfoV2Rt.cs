using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    /// <summary>
    /// Menu:轉碼->櫃數表V2-->ListView轉碼列表
    /// Old Code: Wcf.QuerySP.cs-> GetCounterRollInfoV2
    /// </summary>
    [DataContract]
    public class GetCounterRollInfoV2Rt : BaseRt {
        /*
         Old Param
         * (int pCompNo, string pCageCodeIn,
    /// DateTime pDate, string pShift, string pLineGrp,
    /// string pGroupByCardCode, string pCurrCode, string pShowType)
         */

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public System.DateTime? pDate { get; set; }

        [DataMember]
        public string pShift { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pGroupByCardCode { get; set; }

        [DataMember]
        public string pCounterChipCode { get; set; }

        [DataMember]
        public string pShowType { get; set; }
    }
}