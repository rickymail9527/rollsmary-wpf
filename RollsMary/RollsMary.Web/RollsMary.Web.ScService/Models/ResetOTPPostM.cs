using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace SCService.Models
{
    public class ResetOTPPostM
    {
        public string license_key { get; set; }
        public string sys_source { get; set; }
        public string wRequestID { get; set; }
    }
}