Appointment.destroy_all
Doctor.destroy_all
Patient.destroy_all

doctors_data = {
  "Kardiyoloji" => ["Dr.Ozan Bakırman", "Dr.Canan Karatay", "Dr.Siyami Ersek", "Dr.Yaren Yıldırım"],
  "Dahiliye"    => ["Dr.Faruk Emre Ök", "Dr.Mert Kayar", "Dr.İmge Hamzaçebi", "Dr.Ecem Kılıç"],
  "Nöroloji"    => ["Dr.Zeynep Bakırman", "Dr.Serra Ağır", "Dr.Umut Köse", "Dr.Eda Zeynep Dalgıç"]
}

doctors_data.each do |branch, names|
  names.each do |name|
    Doctor.create!(name: name, branch: branch, is_available: true)
  end
end
