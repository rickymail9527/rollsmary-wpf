using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models.SMS {

    public class SetSunERPSMSModel {

        public long? RowID { get; set; }

        public int? CompNo { get; set; }

        public string SMSType { get; set; }


        public long? ReferRID { get; set; }

        public string UUID { get; set; }

        public string JsonRequest { get; set; }

        public string JsonContent { get; set; }

        public string RecStatus { get; set; }

        public DateTime? CrtDT { get; set; }

        public long? CrtBy { get; set; }

        public DateTime? UpdDT { get; set; }

        public long? UpdBy { get; set; }
        public string Response { get; set; }

        public int? Priority { get; set; }
        public DateTime? ActionDT { get; set; }
    }
}
