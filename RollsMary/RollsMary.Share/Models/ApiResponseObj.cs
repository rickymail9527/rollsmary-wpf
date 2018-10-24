using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Models {
    public class ApiResponseObj {
        public long sessionId { get; set; }
        public char? isSCGunner { get; set; }
        public int errCd { get; set; }
        public string errMsg { get; set; }

        public ApiResponseObj() {
            isSCGunner = null;
            sessionId = -1;
            errCd = -1;
            errMsg = "";
        }
    }

    public class OpTelbApiResponseObj {
        public string tableDesc { get; set; }
        public string zoneCd { get; set; }

        public OpTelbApiResponseObj() {
            tableDesc = "";
            zoneCd = "";
        }
    }
}
