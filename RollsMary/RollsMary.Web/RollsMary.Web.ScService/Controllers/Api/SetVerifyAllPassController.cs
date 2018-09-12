using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using SCService.Models;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Text;
using System.Web.Http;

namespace SCService.Controllers.Api
{
    public class SetVerifyAllPassController : ApiController
    {
        //[HttpPost]
        //public IHttpActionResult SetVerifyAllPass()
        //{
        //    HttpContent content = Request.Content;
        //    string body = content.ReadAsStringAsync().Result;

        //    CustomerInputM CustomerInputM = JsonConvert.DeserializeObject<CustomerInputM>(body);

        //    string returnJson = SCServices.GetRollsMaryWithIVR(CustomerInputM.wRequestID,CustomerInputM.wOneTimePassword,CustomerInputM.wIVRPassword);

        //    if (returnJson != null)
        //    {
        //        return Ok(JObject.Parse(returnJson));
        //    }
        //    return Ok(JObject.Parse(@"{msg:""00""}")); //rolls mary return null
        //}
    }
}
