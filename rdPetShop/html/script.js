window.addEventListener('message', function (event) {
  const data = event.data;

  if (data.action === "showMenu") {
    document.getElementById("animalMenu").style.display = "block";
    document.getElementById("rotateLeft").style.display = "block";
    document.getElementById("rotateRight").style.display = "block";
    document.getElementById("buyButton").style.display = "block";  
    document.getElementById("sellButton").style.display = "block";
    document.getElementById("cornerImage").style.display = "block";



    const container = document.getElementById("animalMenu");
    container.innerHTML = "";

    const niceNames = {
      cat_01: "Cat",
      chop: "Chop",
      poodle: "Poodle",
      pug: "Pug",
      rabbit_01: "Rabbit",
      retriever: "Retriever",
      rottweiler: "Rottweiler",
      shepherd: "Shepherd",
      westy: "Westy"
    };
    
    selectedAnimal = data.animals[0];
    data.animals.forEach(animal => {
    const box = document.createElement("div");
    box.className = "animalBox";
    box.style.position = "relative"; 

    const fileName = animal.model.replace("a_c_", "");
    const img = document.createElement("img");
    img.src = `images/animals/${fileName}.png`;
    img.alt = animal.label;

    const name = document.createElement("span");
    name.textContent = niceNames[fileName] || animal.label;

    const priceContainer = document.createElement("div");
    priceContainer.style.position = "absolute";
    priceContainer.style.top = "5px";           
    priceContainer.style.right = "5px";        
    priceContainer.style.backgroundColor = "rgba(0,0,0,0.5)"; 
    priceContainer.style.padding = "1px 4px";
    priceContainer.style.borderRadius = "5px";
    priceContainer.style.display = "flex";
    priceContainer.style.alignItems = "center";
    priceContainer.style.gap = "4px"; 

    const icon = document.createElement("i");
    icon.className = "fas fa-piggy-bank";
    icon.style.color = "limegreen";
    icon.style.fontSize = "12px";

    const priceText = document.createElement("span");
    priceText.textContent = `${animal.price} $`;
    priceText.style.color = "limegreen";
    priceText.style.fontSize = "12px";
    priceText.style.fontWeight = "bold";
    priceText.textContent = `${animal.price.toLocaleString()} $`;

    priceContainer.appendChild(icon);
    priceContainer.appendChild(priceText);

    box.appendChild(img);
    box.appendChild(name);
    box.appendChild(priceContainer);
    

    box.onclick = () => {
        fetch(`https://${GetParentResourceName()}/spawnAnimal`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ model: animal.model })
        });
    };

    box.addEventListener("click", function () {
    selectedAnimal = animal;

    fetch(`https://${GetParentResourceName()}/spawnAnimal`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({ model: animal.model })
    });

    
});


    container.appendChild(box);
    });

  }

  if (data.action === "hideMenu") {
    document.getElementById("animalMenu").style.display = "none";
    document.getElementById("rotateLeft").style.display = "none";
    document.getElementById("rotateRight").style.display = "none";
    document.getElementById("buyButton").style.display = "none"; 
    document.getElementById("sellButton").style.display = "none";
    document.getElementById("cornerImage").style.display = "none";
  }
  
});


document.addEventListener("keydown", function (e) {
  if (e.key === "Escape") {
    fetch(`https://${GetParentResourceName()}/closeMenu`, {
      method: 'POST'
    });
  }
});

document.getElementById("rotateLeft").addEventListener("click", () => {
  fetch(`https://${GetParentResourceName()}/rotatePreviewAnimal`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ direction: "left" })
  });
});

document.getElementById("rotateRight").addEventListener("click", () => {
  fetch(`https://${GetParentResourceName()}/rotatePreviewAnimal`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ direction: "right" })
  });
});

let currentRotation = 180;

function rotateAnimal(direction) {
  if (!currentAnimal) return;

  if (direction === "left") {
    currentRotation += 15;
  } else if (direction === "right") {
    currentRotation -= 15;
  }

  SetEntityHeading(currentAnimal, currentRotation % 360);
}

document.getElementById("buyButton").addEventListener("click", function () {
    if (!selectedAnimal) return;

    fetch(`https://${GetParentResourceName()}/buyAnimal`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            model: selectedAnimal.model,
            price: selectedAnimal.price,
            label: selectedAnimal.label 
        })
    });
});

let selectedAnimal = null;

document.getElementById("sellButton").addEventListener("click", function () {
  fetch(`https://${GetParentResourceName()}/sellAnimal`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({})
  });
});

