using System;

namespace RollsMary.Web.Models {
    public class ApiResult {
        /// <summary>
        /// 0 – Success, other number for error code
        /// </summary>
        public string Code { get; set; }

        public string Msg { get; set; }
        /// <summary>
        /// Success or other msg
        /// </summary>
        public DateTime Datetime { get; set; }

        public string MachineName { get; set; }
    }
}
