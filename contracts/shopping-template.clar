;; Shopping List Templates Contract
;; Pre-defined templates for common grocery needs

(define-constant contract-owner tx-sender)
(define-constant err-template-not-found (err u200))

(define-map shopping-templates
  uint
  {
    name: (string-utf8 100),
    category: (string-ascii 20),
    items: (string-utf8 1000),
    created-by: principal
  })

(define-data-var next-template-id uint u1)

;; Initialize common templates
(map-set shopping-templates u1 {
  name: u"Weekly Essentials",
  category: "basic",
  items: u"Milk, Bread, Eggs, Butter, Bananas, Apples, Ground Beef, Chicken Breast, Rice, Pasta",
  created-by: contract-owner
})

(map-set shopping-templates u2 {
  name: u"Medication Run",
  category: "pharmacy",
  items: u"Prescription pickup, Vitamins, First aid supplies, Thermometer batteries",
  created-by: contract-owner
})

(map-set shopping-templates u3 {
  name: u"Fresh Produce",
  category: "produce",
  items: u"Tomatoes, Lettuce, Carrots, Onions, Potatoes, Broccoli, Spinach, Bell peppers",
  created-by: contract-owner
})

(define-public (create-template (name (string-utf8 100)) (category (string-ascii 20)) (items (string-utf8 1000)))
  (let ((template-id (var-get next-template-id)))
    (map-set shopping-templates template-id {
      name: name,
      category: category,
      items: items,
      created-by: tx-sender
    })
    (var-set next-template-id (+ template-id u1))
    (ok template-id)))

(define-read-only (get-template (template-id uint))
  (map-get? shopping-templates template-id))

(define-read-only (get-next-template-id)
  (var-get next-template-id))
