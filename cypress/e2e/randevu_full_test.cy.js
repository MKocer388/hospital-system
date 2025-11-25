// cypress/e2e/randevu_full_test.cy.js

describe('🏥 Google Antigravity MHRS - DEMO VIDEO', () => {

    const API_URL = 'http://localhost:3000';

    // Video daha net görünsün diye biraz uzun beklemeler
    const W = {
        tiny: 200,
        short: 500,
        medium: 1200,
        long: 2500
    };

    // Tüm testlerden ÖNCE sadece 1 kez DB temizle
    before(() => {
        cy.viewport(1400, 900);

        // Tüm randevuları temizle
        cy.request('GET', `${API_URL}/appointments`).then((response) => {
            const appointments = response.body;
            appointments.forEach((appt) => {
                cy.request('DELETE', `${API_URL}/appointments/${appt.id}`);
            });
        });
    });

    // Her testin başında sayfayı aç + doktorları bekle
    const openPageAndWait = () => {
        cy.visit('frontend/index.html');
        cy.wait(W.medium);

        // Branş listesi hazır mı? (DOM’da 3 branş var mı)
        cy.get('#branchBtn').should('be.visible');
        cy.get('#branchList .dropdown-item').should('have.length', 3);
    };

    // ====================================================
    // 1️⃣ TEST: Kardiyoloji randevusu alma
    // ====================================================
    it('1️⃣ Kardiyoloji bölümünden randevu alma', () => {
        openPageAndWait();

        // Hasta adını yaz – yazışı videoda görünsün
        cy.get('#patientName').clear().type('Nurettin Şenyer', { delay: 80 });
        cy.wait(W.short);

        // === BRANŞ SEÇİMİ ===
        cy.get('#branchBtn').click();
        cy.get('#branchList').should('be.visible');

        // 3 branşın hepsi görünsün
        cy.get('#branchList .dropdown-item').should('have.length', 3);
        cy.contains('#branchList .dropdown-item', 'Kardiyoloji').should('be.visible');

        cy.wait(W.long); // liste videoda net görünsün

        cy.contains('#branchList .dropdown-item', 'Kardiyoloji').click();
        cy.wait(W.short);

        // === DOKTOR SEÇİMİ ===
        cy.get('#doctorBtn').should('not.have.class', 'disabled').click();
        cy.get('#doctorList').should('be.visible');

        // Kardiyolojideki 4 doktorun hepsi görünsün
        cy.get('#doctorList .dropdown-item').should('have.length', 4);
        cy.wait(W.long); // doktor listesi videoda net görünsün

        cy.contains('#doctorList .dropdown-item', 'Dr.Ozan Bakırman').should('be.visible');
        cy.contains('#doctorList .dropdown-item', 'Dr.Ozan Bakırman').click();
        cy.wait(W.short);

        // Tarih
        cy.get('#appDate').clear().type('2025-12-05T14:30', { delay: 25 });
        cy.wait(W.short);

        // Randevuyu onayla
        cy.get('#bookBtn').click();
        cy.wait(W.medium);
        cy.get('#resultMessage').should('contain', 'Başarılı');

        // Tabloya yansıdı mı?
        cy.get('#myApptList').within(() => {
            cy.contains('Dr.Ozan Bakırman');
            cy.contains('Kardiyoloji');
        });

        cy.wait(W.short);
    });

    // ====================================================
    // 2️⃣ TEST: Dahiliye randevusu alma
    // ====================================================
    it('2️⃣ Dahiliye bölümünden randevu alma', () => {
        openPageAndWait(); // Sayfayı yeniden aç, ilk testteki randevu DB’de duruyor

        // Hasta adını tekrar yaz
        cy.get('#patientName').clear().type('Nurettin Şenyer', { delay: 80 });
        cy.wait(W.short);

        // === BRANŞ SEÇİMİ ===
        cy.get('#branchBtn').click();
        cy.get('#branchList').should('be.visible');

        // 3 branş yine görünsün
        cy.get('#branchList .dropdown-item').should('have.length', 3);
        cy.contains('#branchList .dropdown-item', 'Dahiliye').should('be.visible');

        cy.wait(W.long);
        cy.contains('#branchList .dropdown-item', 'Dahiliye').click();
        cy.wait(W.short);

        // === DOKTOR SEÇİMİ ===
        cy.get('#doctorBtn').should('not.have.class', 'disabled').click();
        cy.get('#doctorList').should('be.visible');

        // Dahiliyede 4 doktor görünsün
        cy.get('#doctorList .dropdown-item').should('have.length', 4);
        cy.wait(W.long);

        cy.contains('#doctorList .dropdown-item', 'Dr.Mert Kayar').should('be.visible');
        cy.contains('#doctorList .dropdown-item', 'Dr.Mert Kayar').click();
        cy.wait(W.short);

        // Tarih
        cy.get('#appDate').clear().type('2025-12-01T09:00', { delay: 25 });
        cy.wait(W.short);

        // Randevuyu onayla
        cy.get('#bookBtn').click();
        cy.wait(W.medium);
        cy.get('#resultMessage').should('contain', 'Başarılı');

        // Artık en az 2 randevu olmalı (Kardiyoloji + Dahiliye)
        cy.get('#myApptList tr').should('have.length.at.least', 2);
        cy.get('#myApptList').within(() => {
            cy.contains('Dr.Ozan Bakırman');
            cy.contains('Kardiyoloji');
            cy.contains('Dr.Mert Kayar');
            cy.contains('Dahiliye');
        });

        cy.wait(W.short);
    });

    // ====================================================
    // 3️⃣ TEST: Kardiyoloji randevu detayı
    // ====================================================
    it('3️⃣ Kardiyoloji randevusunun detaylarını görme', () => {
        openPageAndWait();

        // Kardiyoloji randevusunu bul ve Detay butonuna tıkla
        cy.contains('#myApptList tr', 'Dr.Ozan Bakırman').within(() => {
            cy.get('.btn-detay').should('be.visible').click();
        });

        cy.wait(W.medium);

        // Detay modalı görünsün
        cy.get('#detailModal').should('be.visible');
        cy.get('#mPatient').should('be.visible').and('contain', 'Nurettin Şenyer');
        cy.get('#mDoctor').should('be.visible').and('contain', 'Dr.Ozan Bakırman');
        cy.get('#mBranch').should('be.visible').and('contain', 'Kardiyoloji');
        cy.get('#mDate').should('be.visible').and('not.be.empty');

        cy.wait(W.long); // Detay ekranı videoda okunaklı dursun

        cy.get('#closeDetailBtn').should('be.visible').click();
        cy.wait(W.short);
    });

    // ====================================================
    // 4️⃣ TEST: Dahiliye randevusunu silme
    // ====================================================
    it('4️⃣ Dahiliye randevusunu silme', () => {
        openPageAndWait();

        // Dahiliye randevusunu bul ve Sil butonuna tıkla
        cy.contains('#myApptList tr', 'Dr.Mert Kayar').within(() => {
            cy.get('.btn-sil').should('be.visible').click();
        });

        cy.wait(W.medium);

        // Silme modalı ve metinler görünsün
        cy.get('#deleteConfirmModal').should('be.visible');

        // Başlık
        cy.contains('#deleteConfirmModal', 'Silmek İstiyor musunuz?').should('be.visible');
        // Açıklama
        cy.contains('#deleteConfirmModal', 'Randevunuz kalıcı olarak silinecektir').should('be.visible');

        cy.wait(W.long); // Uyarı yazısı videoda net gözüksün

        // Evet, Sil
        cy.get('#confirmDeleteBtn').should('be.visible').click();

        // ✅ Silme işleminden sonra tabloyu güncellenmiş haliyle göster
        cy.wait(W.medium);

        // Dahiliye randevusu silinmiş olmalı
        cy.get('#myApptList').should('not.contain', 'Dr.Mert Kayar');
        cy.get('#myApptList').should('not.contain', 'Dahiliye');

        // 🔍 Son durumu videoda NET görmek için ekstra bekleme
        cy.wait(W.long);   // burada artık silinmiş tablo birkaç saniye ekranda kalacak
    });

});
