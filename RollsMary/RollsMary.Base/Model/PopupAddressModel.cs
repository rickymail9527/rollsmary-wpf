using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.ComponentModel;

namespace RollsMary.Base.Model {
    public class PopupAddressModel : ModelBase {

        public AddressType AddressType { get; set; }

        /// <summary>
        /// 輸入時國家碼
        /// </summary>
        [DefaultValue("")]
        public string wCountryCode { get; set; }

        [DefaultValue("")]
        public string wRefCode { get; set; }

        /// <summary>
        /// 返回時國家碼
        /// </summary>
        [DefaultValue("")]
        public string wCode { get; set; }

        /// <summary>
        /// 返回時中文地址
        /// </summary>
        [DefaultValue("")]
        public string wCName { get; set; }

        /// <summary>
        /// 返回時英文地址
        /// </summary>
        [DefaultValue("")]
        public string wEName { get; set; }

    }
}
