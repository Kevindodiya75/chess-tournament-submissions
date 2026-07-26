const form = document.getElementById("playerForm");

if (form) {

    loadPlayers();

    form.addEventListener("submit", function(e) {

        e.preventDefault();

        const player = {

            playerName: document.getElementById("playerName").value,
            age: document.getElementById("age").value,
            gender: document.getElementById("gender").value,
            email: document.getElementById("email").value,
            country: document.getElementById("country").value,
            rating: document.getElementById("rating").value

        };

		let url="/players";
		let method="POST";

		if(editId!=null){

		    url="/players/"+editId;

		    method="PUT";

		}

		fetch(url,{

		    method:method,

		    headers:{

		        "Content-Type":"application/json"

		    },

		    body:JSON.stringify(player)

		})

		.then(res=>res.json())

		.then(()=>{

		    alert("Saved Successfully");

		    editId=null;

		    form.reset();

		    loadPlayers();

		});

    });

}

function loadPlayers() {

    fetch("/players")
    .then(res => res.json())
    .then(players => {

        let table = document.getElementById("playerTable");
        table.innerHTML = "";

        players.forEach(player => {

            table.innerHTML += `
            <tr>
                <td>${player.playerId}</td>
                <td>${player.playerName}</td>
                <td>${player.age}</td>
                <td>${player.country}</td>
                <td>${player.rating}</td>

                <td>
                    <button onclick="editPlayer(${player.playerId})">Edit</button>

                    <button onclick="deletePlayer(${player.playerId})">Delete</button>
                </td>
            </tr>
            `;

        });

    });

}
let editId = null;

function editPlayer(id){

    fetch("/players/" + id)
    .then(res=>res.json())
    .then(player=>{

        editId=id;

        document.getElementById("playerName").value=player.playerName;
        document.getElementById("age").value=player.age;
        document.getElementById("gender").value=player.gender;
        document.getElementById("email").value=player.email;
        document.getElementById("country").value=player.country;
        document.getElementById("rating").value=player.rating;

    });

}
function deletePlayer(id){

    if(confirm("Delete this player?")){

        fetch("/players/" + id,{

            method:"DELETE"

        })
        .then(()=>{

            alert("Player Deleted");

            loadPlayers();

        });

    }

}
