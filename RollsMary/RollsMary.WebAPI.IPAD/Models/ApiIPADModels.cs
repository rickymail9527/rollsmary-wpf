using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Helper;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.IPAD.Models {
    public class IPAD_LoginResult : WsMsg {

        public IPAD_ProcessLoginResult data { get; set; }
        public IPAD_LoginResult() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new IPAD_ProcessLoginResult();
        }
    }

    public class IPAD_SysTableLst : WsMsg {

        public List<IPAD_GetSysTableResult> data { get; set; }
        public IPAD_SysTableLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<IPAD_GetSysTableResult>();
        }
    }

    public class IPAD_LookUpLst : WsMsg {

        public List<IPAD_GetLookUpResult> data { get; set; }
        public IPAD_LookUpLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<IPAD_GetLookUpResult>();
        }
    }

    public class IPAD_FloorPlanLst : WsMsg {

        public List<IPAD_GetFloorPlanResult> data { get; set; }
        public IPAD_FloorPlanLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<IPAD_GetFloorPlanResult>();
        }
    }

    public class IPAD_SetCustWinLossInfo : WsMsg {

        public long RowId { get; set; }
        public IPAD_SetCustWinLossInfo() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            RowId = -1;
        }
    }

    public class IPAD_FloorPlanBackgroundInfo : WsMsg {

        public List<IPAD_GetDocumentByCategoryTypeResult> wLst { get; set; }
        public List<byte[]> wByteFileLst { get; set; }
        public IPAD_FloorPlanBackgroundInfo() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            wLst = new List<IPAD_GetDocumentByCategoryTypeResult>();
            wByteFileLst = new List<byte[]>();
        }
    }
}