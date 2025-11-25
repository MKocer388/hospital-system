Given('{string} adında ve {string} branşında müsait bir doktor var') do |isim, brans|
  @doktor = Doctor.create!(name: isim, branch: brans, is_available: true)
end

Given('{string} adında bir hasta sistemde kayıtlı') do |isim|
  @hasta = Patient.create!(name: isim, identity_number: "12345678901")
end

When('{string}, {string} için randevu talep ettiğinde') do |hasta_adi, doktor_adi|
  # Gönderilecek veri
  payload = {
    appointment: {
      doctor_id: @doktor.id,
      patient_id: @hasta.id,
      appointment_date: (Time.now + 1.day).iso8601
    }
  }
  
  # İsteği gönderiyoruz
  post '/appointments', payload.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Then('Sistem randevuyu onaylamalıdır') do
  # Son gelen yanıtın durum kodu 201 (Created) mi?
  assert_equal 201, last_response.status
end

Then('{string} artık müsait görünmemelidir') do |doktor_adi|
  @doktor.reload
  # Doktorun müsaitlik durumu false olmalı
  assert_equal false, @doktor.is_available
end