using Microstar.Navigator.MvvmSharp;
using Newtonsoft.Json;
using RollsMary.Share.Resources;
using System;
using System.ComponentModel.DataAnnotations;

namespace CRM.Booking.Model {
    public sealed class DeptRoomLogModel : MvvmObserver {
        private bool __isEditabled = true;
        [JsonIgnore]
        public bool IsEditabled {
            get { return __isEditabled; }
            set { this.SetValue(ref __isEditabled, value); }
        }

        private bool __isEdit;
        [JsonIgnore]
        public bool IsEdit {
            get { return __isEdit; }
            set { this.SetValue(ref __isEdit, value); }
        }

        private bool __isBusy;
        [JsonIgnore]
        public bool IsBusy {
            get { return __isBusy; }
            set { this.SetValue(ref __isBusy, value); }
        }

        [JsonIgnore]
        public long RowId { get; set; }

        private string __agentCodeIn;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtAgentCodeInTitle))]
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set { this.SetValue(ref __agentCodeIn, value); }
        }

        private string __remark;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtRemarkContentTitle))]
        public string Remark {
            get { return __remark; }
            set { this.SetValue(ref __remark, value); }
        }

        private DateTime? __remarkDate = DateTime.Now.Date;
        [Required(ErrorMessage = nameof(Lang.txtRemarkDateTitle))]
        public DateTime? RemarkDate {
            get { return __remarkDate; }
            set { this.SetValue(ref __remarkDate, value); }
        }

        private TimeSpan? __remarkTime = DateTime.Now.TimeOfDay;
        [Required(ErrorMessage = nameof(Lang.txtRemarkTimeTitle))]
        public TimeSpan? RemarkTime {
            get { return __remarkTime; }
            set { this.SetValue(ref __remarkTime, value); }
        }

        private bool __isHighly;
        public bool IsHighly {
            get { return __isHighly; }
            set { this.SetValue(ref __isHighly, value); }
        }

        private bool __status;
        [JsonIgnore]
        public bool Status {
            get { return __status; }
            set { this.SetValue(ref __status, value); }
        }

        private string __updByDept;
        [JsonIgnore]
        public string UpdByDept {
            get { return __updByDept; }
            set { this.SetValue(ref __updByDept, value); }
        }

        private string __updBy;
        [JsonIgnore]
        public string UpdBy {
            get { return __updBy; }
            set { this.SetValue(ref __updBy, value); }
        }

        private DateTime? __updDt;
        [JsonIgnore]
        public DateTime? UpdDt {
            get { return __updDt; }
            set { this.SetValue(ref __updDt, value); }
        }
    }
}
