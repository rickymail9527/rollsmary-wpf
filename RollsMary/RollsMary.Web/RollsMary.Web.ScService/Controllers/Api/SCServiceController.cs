using SCService.Models;
using System;
using System.Web.Http;
using System.Web.Http.Cors;

namespace SCService.Controllers.Api {
    [EnableCors(origins: "*", headers: "*", methods: "*")]
    [RoutePrefix("api/v1/ScService")]
    public class SCServiceController : ApiController {
        [HttpPost]
        [Route("SetResetOTP")]
        public VerifyResult SetResetOTP(ResetOTPPostM postM) {
            VerifyResult result = new VerifyResult();

            result = SCServices.SetResetOTP(postM.wRequestID, postM.sys_source);

            return result;
        }

        [HttpPost]
        [Route("GetRequestIDRemainTime")]
        public RemainTimeM GetRequestIDRemainTime(ResetOTPPostM postM) {
            RemainTimeM result = new RemainTimeM();

            result = SCServices.GetRequestIDRemainTime(postM.wRequestID, postM.sys_source);

            return result;
        }

        [HttpPost]
        [Route("SetResetAgentLock")]
        public ResetAgentLockResult SetResetAgentLock(ResetAgentLockPostM postM) {
            ResetAgentLockResult result = SCServices.SetResetAgentLock(postM);

            return result;
        }

        [HttpPost]
        [Route("Customer/Input")]
        public VerifyResult CustomerInput(CustomerInputVM input) {
            VerifyResult VerifyResult = new VerifyResult();

            Guid scRequestId = Guid.NewGuid();
            string ivrPassword = string.Empty;
            if (String.IsNullOrEmpty(input.wOneTimePassword)) {
                input.wOneTimePassword = "-";
            }

            if (input.sys_source == "TG" || input.sys_source == "SUNTRIP") {
                ivrPassword = "-";
                VerifyResult = SCServices.GetRollsMaryWithIVR(input.requestId, input.wOneTimePassword, input.sys_source, ivrPassword, 0, scRequestId);
            }
            if (input.sys_source == "SUN") {
                ivrPassword = input.ivrPassword1 + input.ivrPassword2 + input.ivrPassword3 + input.ivrPassword4;
                VerifyResult = SCServices.GetRollsMaryWithIVR(input.requestId, input.wOneTimePassword, input.sys_source, ivrPassword, 0, scRequestId);

                VerifyResult.wRequestID = input.requestId;
            }
            if (input.sys_source == "BTM") {
                ivrPassword = input.ivrPasswordFull;
                VerifyResult = SCServices.GetRollsMaryWithIVR(input.requestId, input.wOneTimePassword, input.sys_source, ivrPassword, 0, scRequestId);
            }
            return VerifyResult;
        }
    }
}
