using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace SCService.Models
{
    public class VerifyResult
    {
        public string wRequestID { get; set;}
  
        public string wStatus { get; set; }
        public string wStatusMsg { get; set; }
        public string wMsgNo { get; set; }
        public string wSuccess { get; set; }
        public string wMsg { get; set; }
        public string wMachineName { get; set; }

        public string scMsgNo { get; set; }
        public string scMsg { get; set; }
    }
}