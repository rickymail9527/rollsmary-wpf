using System;

namespace AcsFabric.Data.Attributes {

    public class UI : Attribute {
        protected string _FieldType = "textfield";
        protected int _TabIndex = -1;
        protected bool _AllowBlank = true;
        protected bool _Hidden = false;
        protected bool _ReadOnly = false;
        protected string _DataRef = "";
        protected string _MinValue = "";
        protected string _MaxValue = "";
        protected int _MinLength = -1;
        protected int _MaxLength = -1;
        protected string _FormatMask = "";
        protected int _DecimalPrecision = 0;
        protected string _DefaultValue = "";
        protected bool _ForGrid = true;
        protected bool _ForForm = true;
        protected string _JSType = "";
        protected bool _NoRender = false;

        public UI() {
        }

        public UI(string pFieldType) {
            _FieldType = pFieldType;
        }

        public UI(string pType, bool pAllowBlank, bool pHidden, bool pReadOnly,
            string pMin, string pMax, int pDecPlace, string pMask, string pDataRef, bool pForGrid, bool pForForm) {
            _FieldType = pType;
            _AllowBlank = pAllowBlank;
            _Hidden = pHidden;
            _ReadOnly = pReadOnly;
            _DataRef = pDataRef;
            _MinValue = pMin;
            _MaxValue = pMax;
            _FormatMask = pMask;
            _ForGrid = true;
            _ForForm = true;
        }

        public string FieldType {
            get { return _FieldType; }
            set { _FieldType = value; }
        }

        public int TabIndex {
            get { return _TabIndex; }
            set { _TabIndex = value; }
        }

        public bool AllowBlank {
            get { return _AllowBlank; }
            set { _AllowBlank = value; }
        }

        public bool Hidden {
            get { return _Hidden; }
            set { _Hidden = value; }
        }

        public bool ReadOnly {
            get { return _ReadOnly; }
            set { _ReadOnly = value; }
        }

        public string DataRef {
            get { return _DataRef; }
            set { _DataRef = value; }
        }

        public string MinValue {
            get { return _MinValue; }
            set { _MinValue = value; }
        }

        public string MaxValue {
            get { return _MaxValue; }
            set { _MaxValue = value; }
        }

        public int MinLength {
            get { return _MinLength; }
            set { _MinLength = value; }
        }

        public int MaxLength {
            get { return _MaxLength; }
            set { _MaxLength = value; }
        }

        public string FormatMask {
            get { return _FormatMask; }
            set { _FormatMask = value; }
        }

        public int DecimalPrecision {
            get { return _DecimalPrecision; }
            set { _DecimalPrecision = value; }
        }

        public string DefaultValue {
            get { return _DefaultValue; }
            set { _DefaultValue = value; }
        }

        public bool ForGrid {
            get { return _ForGrid; }
            set { _ForGrid = value; }
        }

        public bool ForForm {
            get { return _ForForm; }
            set { _ForForm = value; }
        }

        public string JSType {
            get { return _JSType; }
            set { _JSType = value; }
        }

        public bool NoRender {
            get { return _NoRender; }
            set { _NoRender = value; }
        }
    }
}