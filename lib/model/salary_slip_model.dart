class SalarySlipModel {
  Slipdata? slipdata;

  SalarySlipModel({this.slipdata});

  SalarySlipModel.fromJson(Map<String, dynamic> json) {
    slipdata =
        json['slipdata'] != null ? Slipdata.fromJson(json['slipdata']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (slipdata != null) {
      data['slipdata'] = slipdata!.toJson();
    }
    return data;
  }
}

class Slipdata {
  String? id;
  String? employeeId;
  String? salary;
  String? month;
  String? year;
  String? employeeCode;
  String? monthDays;
  String? workedDays;
  String? pfNo;
  String? absent;
  String? wagesPerDay;
  String? basicSalaryDa;
  String? hra;
  String? cca;
  String? medical;
  String? conveyance;
  String? exGracia;
  String? totalEarning;
  String? absentDeduction;
  String? professionalTax;
  String? providentFund;
  String? tds;
  String? esic;
  String? labourWelfareFund;
  String? totalDeducations;
  String? netSalary;
  String? status;
  String? created;

  Slipdata(
      {this.id,
      this.employeeId,
      this.salary,
      this.month,
      this.year,
      this.employeeCode,
      this.monthDays,
      this.workedDays,
      this.pfNo,
      this.absent,
      this.wagesPerDay,
      this.basicSalaryDa,
      this.hra,
      this.cca,
      this.medical,
      this.conveyance,
      this.exGracia,
      this.totalEarning,
      this.absentDeduction,
      this.professionalTax,
      this.providentFund,
      this.tds,
      this.esic,
      this.labourWelfareFund,
      this.totalDeducations,
      this.netSalary,
      this.status,
      this.created});

  Slipdata.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    employeeId = json['employee_id'];
    salary = json['salary'];
    month = json['month'];
    year = json['year'];
    employeeCode = json['employee_code'];
    monthDays = json['month_days'];
    workedDays = json['worked_days'];
    pfNo = json['pf_no'];
    absent = json['absent'];
    wagesPerDay = json['wages_per_day'];
    basicSalaryDa = json['basic_salary_da'];
    hra = json['hra'];
    cca = json['cca'];
    medical = json['medical'];
    conveyance = json['conveyance'];
    exGracia = json['ex_gracia'];
    totalEarning = json['total_earning'];
    absentDeduction = json['absent_deduction'];
    professionalTax = json['professional_tax'];
    providentFund = json['provident_fund'];
    tds = json['tds'];
    esic = json['esic'];
    labourWelfareFund = json['labour_welfare_fund'];
    totalDeducations = json['total_deducations'];
    netSalary = json['net_salary'];
    status = json['status'];
    created = json['created'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['employee_id'] = employeeId;
    data['salary'] = salary;
    data['month'] = month;
    data['year'] = year;
    data['employee_code'] = employeeCode;
    data['month_days'] = monthDays;
    data['worked_days'] = workedDays;
    data['pf_no'] = pfNo;
    data['absent'] = absent;
    data['wages_per_day'] = wagesPerDay;
    data['basic_salary_da'] = basicSalaryDa;
    data['hra'] = hra;
    data['cca'] = cca;
    data['medical'] = medical;
    data['conveyance'] = conveyance;
    data['ex_gracia'] = exGracia;
    data['total_earning'] = totalEarning;
    data['absent_deduction'] = absentDeduction;
    data['professional_tax'] = professionalTax;
    data['provident_fund'] = providentFund;
    data['tds'] = tds;
    data['esic'] = esic;
    data['labour_welfare_fund'] = labourWelfareFund;
    data['total_deducations'] = totalDeducations;
    data['net_salary'] = netSalary;
    data['status'] = status;
    data['created'] = created;
    return data;
  }
}
