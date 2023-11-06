using RollsMary.Share.Models;

namespace RollsMary.Base.Model {
    public class IVRActionVerifyRequestModel : ModelBase {
        public decimal wAmount { get; set; }

        public string wCurrCode { get; set; }

        public string wSourceCurrCode { get; set; }

        public decimal wSourceAmount { get; set; }

        /// <summary>
        /// OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wTranGuid)
        /// </summary>
        public long wIVRActionVerifyRequestDtlRid { get; set; }
    }
}
