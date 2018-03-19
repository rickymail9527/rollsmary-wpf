using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using RollsMary.WebAPI.SUN.ReportService;
using RollsMary.Share.Global;
using System.ServiceModel;
using System.Threading.Tasks;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Report;
using System.Web.Configuration;

namespace RollsMary.WebAPI.SUN.Service
{
    public class ReportRepository : IReportService
    {
        private ReportServiceClient CreateClient()
        {
            WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            _certBaseBinding.Security.Message.EstablishSecurityContext = false;

            EndpointAddress endpoint = new EndpointAddress(WebConfigurationManager.AppSettings["EndPointAddress"] + "ReportService.svc");
            Acs.Gz.ServiceModel.CertEncode.CertEncodeValue = "AwAAAAEAAAAUAAAAD5ds3wO/O/D/qXDb2d8uSC/50LUgAAAAAQAAAAADAAAwggL8MIIB6KADAgECAhAyBX5RvhDZu0xU/iU1Sr30MAkGBSsOAwIdBQAwFzEVMBMGA1UEAxMMUm9sbHNNYXJ5V2NmMB4XDTE0MTIzMTE2MDAwMFoXDTQ5MTIzMTE2MDAwMFowFzEVMBMGA1UEAxMMUm9sbHNNYXJ5V2NmMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAwvhWL99VFoZ/V7g1u70KMwmi5JkKFe59cg0uIPldB5xyfycxba2rEZpXBSfux6Jx/W0ehuUCR7zHP771h961tCqBqqa2pHdu7Cf6oqr3QEsjXX94CiET6Wln8s8MA0kRMDJSPZrrBb3uigubbkq09NdFW+NMxwraLNixz6SJ7lH3+g/taCPqVUJWGUWKBsrN7WSF6w70ByVND2CAxmhId7D9JxWsR1E5Qn73+Ql4+Gji4K8s3+JaPqAypmFJK8zRs3r5QrWbWjn2odohJG9TgiiIBPijkHQy8PXUhyFoGWO6xZJqwqrrFYjkxmZX/1EuvAwP2tQ8BfAL1wVLMgyFDwIDAQABo0wwSjBIBgNVHQEEQTA/gBBW7WD3R71CWmBNfWHKLh9NoRkwFzEVMBMGA1UEAxMMUm9sbHNNYXJ5V2NmghAyBX5RvhDZu0xU/iU1Sr30MAkGBSsOAwIdBQADggEBAJBUxjl7FBpvdEKORgRzGEaFbkZI+DTho0pJdKwZ9qbYt2qtXxuJoWk8w1ceCgheZDmLt3LWLqf0cO5C6Ij0qITG59PBHanQY9yTbTq8TugMbfjTfIdLr6gycicdvVjGPOXqanLdAJaJP7XTvJOQMGBdOVBvO1K6cttduV0iA7nmh53vxNAiLH6hnevXjwQm4MDetzOd9TABUTkQDLUTK3qH0GaD22IejOX9dxf8AEvPAyTIPTuDLJMDy+wqEPfAFF2due6cXZnJ9Av9tHFNhnitrukpgdGAeKz20fsLV6VrYG6hvADr3XtdhmbzUVkSXllYb7JImomGHeYDvSmRW9w=";

            ReportServiceClient _client = new ReportServiceClient(_certBaseBinding, endpoint);
            Acs.Gz.ServiceModel.Proxy<ReportService.IReportService>.Configure(_client);
            return _client;
        }

        public  GetActiveRptRp ActiveRptAsync(RollsMary.Data.RequestModels.GetExcelExportRt pRt)
        {
            GetActiveRptRp _rtn = new GetActiveRptRp();
            using (var _client = CreateClient())
            {
                try
                {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn =  _client.ActiveRpt(pRt);
                }
                catch (Exception _ex)
                {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GenAccessTokenRp GenAccessToken(GenAccessTokenRt rt)
        {
            throw new NotImplementedException();
        }

        public Task<GenAccessTokenRp> GenAccessTokenAsync(GenAccessTokenRt rt)
        {
            throw new NotImplementedException();
        }

        public GetExcelExportRp ExcelExport(GetExcelExportRt rt)
        {
            throw new NotImplementedException();
        }

        public Task<GetExcelExportRp> ExcelExportAsync(GetExcelExportRt rt)
        {
            throw new NotImplementedException();
        }

        public GetActiveRptRp ActiveRpt(GetExcelExportRt rt)
        {
            throw new NotImplementedException();
        }

        public GetParamListRp GetParamList(GetParamListRt rt)
        {
            throw new NotImplementedException();
        }

        public Task<GetParamListRp> GetParamListAsync(GetParamListRt rt)
        {
            throw new NotImplementedException();
        }

        public GetReportListRp GetReportList(GetReportListRt rt)
        {
            throw new NotImplementedException();
        }

        public Task<GetReportListRp> GetReportListAsync(GetReportListRt rt)
        {
            throw new NotImplementedException();
        }

        public GetReportGrpListRp GetReportGrpList(GetReportListRt rt)
        {
            throw new NotImplementedException();
        }

        public Task<GetReportGrpListRp> GetReportGrpListAsync(GetReportListRt rt)
        {
            throw new NotImplementedException();
        }

        public GetReportAccountingOptLstRp GetReportAccountingOptLst(OnlyBaseRt rt)
        {
            throw new NotImplementedException();
        }

        public Task<GetReportAccountingOptLstRp> GetReportAccountingOptLstAsync(OnlyBaseRt rt)
        {
            throw new NotImplementedException();
        }

        public OPDB_GetReportOperateCompOptLst_REPORTRp OPDB_GetReportOperateCompOptLst_REPORT()
        {
            throw new NotImplementedException();
        }

        public Task<OPDB_GetReportOperateCompOptLst_REPORTRp> OPDB_GetReportOperateCompOptLst_REPORTAsync()
        {
            throw new NotImplementedException();
        }

        public GetCompNameList_ByCompNoListRp GetCompNameList_ByCompNoList(GetCompNameList_ByCompNoListRt rt)
        {
            throw new NotImplementedException();
        }

        public Task<GetCompNameList_ByCompNoListRp> GetCompNameList_ByCompNoListAsync(GetCompNameList_ByCompNoListRt rt)
        {
            throw new NotImplementedException();
        }

        Task<GetActiveRptRp> IReportService.ActiveRptAsync(GetExcelExportRt rt)
        {
            throw new NotImplementedException();
        }
    }
}