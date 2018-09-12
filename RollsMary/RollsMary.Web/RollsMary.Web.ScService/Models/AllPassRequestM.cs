using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace SCService.Models
{
    public class AllPassRequestM
    {
        public string license_key { get; set; }
        public string sys_source { get; set; }
        public string sys_function { get; set; }
        public string wRequestID { get; set; }
        public string wOneTimePassword { get; set; }
        public string wIVRPassword { get; set; }

    }
}