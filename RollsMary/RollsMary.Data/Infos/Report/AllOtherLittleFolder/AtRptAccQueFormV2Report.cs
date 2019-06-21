using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using RollsMary.Data.Helpers;
using RollsMary.Data.RequestModels.Report;
using System.Data.Linq;
using System.Windows.Media.Imaging;
using System.IO;

namespace RollsMary.Data.Infos.Report {

    public class AtRptAccQueFormV2Report : BaseActiveReport, IActiveReport {
        private string _agentCodeIn = string.Empty;

        public AtRptAccQueFormV2Report(NameValueCollection valCollect) {
            __valCollect = valCollect;

            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            if (__valCollect["pAgentCodeIn"] is string)
                _agentCodeIn = __valCollect["pAgentCodeIn"].ToString();

            var _info = new ReportInfo();
            GetRptAccQueFormDataV2Result _AccQueFormLst = _info.GetRptAccQueFormV2(_agentCodeIn);
            AtRptQuestionnaireFormV2 rptAccQueForm = new AtRptQuestionnaireFormV2();


            rptAccQueForm.DataSource = _AccQueFormLst;
            rptAccQueForm.SetParam(_AccQueFormLst);

            rptAccQueForm.Run(false);
            return ExportPDF(rptAccQueForm.Document);
        }

    }
}