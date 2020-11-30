using RollsMary.Share.WebAPI.Models;
using RollsMary.Share.WebAPI.Models.Constants;
using System.Collections.Generic;
using System.Net;
using System.Net.Http;
using System.Web.Http;
using System.Web.Http.Filters;

namespace RollsMary.WebAPI.Finance.Models.Attributes {
    public class ExceptionHandlingAttribute : ExceptionFilterAttribute {
        private readonly IList<int> WarnErrCdList = new List<int>()
        {
            5002, //Token Expired
            5006, //Staff not ready. Possible reason: member switch table
            5011, //Visitor Session End
            5004, //Call Rollex Error: ERR_ACCOUNT_NOT_FOUND
            5003, //Call Rollex Error: ERR_PASSWORD_MISMATCH
            1010, //Invalid action code
            4004, //Call Rollex Error: Credit not enough
            3007, //Member has bet on the tables and waiting for the game result
            1107, //Online Member did not enter zone. No follower allowed
            1009, //Online Member session not found. No follower allowed
            2004, //Non-refundable credit amount not enough
            1008, //Invalid Password
            3021, //This change cause negative balance to take place
            7013, //This transaction has been done already
            6001, //Member go offline
            1006, //Member has not select a table yet
        };

        public override void OnException(HttpActionExecutedContext context) {
            var statusCode = HttpStatusCode.BadRequest;
            var error = new HttpError();

            //Dictionary<string, object> serilogPropsDir = new Dictionary<string, object>();
            //serilogPropsDir.Add("Route", string.Join("/", context.Request.GetRouteData().Values.Select(p => p.Value)));

            var exception = context.Exception as FinanceException;
            if (exception != null) {
                statusCode = HttpStatusCode.BadRequest;
                FinanceException ex = exception;

                //error.Add("isSuccess", false);
                error.Add("errCd", ex.Code);
                error.Add("errMsg", ex.ErrMessage);
#if LAB || DEBUG
                //error.Add("errStack", ex.ToString());
                //error.Add("requestModel", context.ActionContext.ActionArguments);
#endif
                //error.Add("extra", ex.Extra.ToJson());

                //string msg = "{@SeriLogModel}";

                context.Response = context.Request.CreateErrorResponse(statusCode, error);
            } else {
                var errCd = (int)FinanceErrorCode.SystemFailed;

                error.Add("isSuccess", false);
                error.Add("errCd", errCd);
                error.Add("errMsg", context.Exception.Message);
#if LAB || DEBUG
                error.Add("errStack", context.Exception.ToString());
                error.Add("requestModel", context.ActionContext.ActionArguments);
#endif

                throw new HttpResponseException(context.Request.CreateErrorResponse(statusCode, error));
            }
        }
    }
}