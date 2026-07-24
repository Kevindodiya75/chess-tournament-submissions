<script>

import {
    getRankings
} from "../lib/storage";


let rankings = getRankings();



function refresh(){

    rankings = getRankings();

}



</script>


<div class="container">


<h1>
🏆 Final Rankings
</h1>




{#if rankings.length === 0}


<div class="empty">

<h2>
No rankings available
</h2>

<p>
Complete a tournament to see results.
</p>

</div>




{:else}



<div class="ranking">



<div class="rank first">


<h2>
🥇 1st Place
</h2>


<h3>
{rankings[0].name}
</h3>


<p>
Rating: {rankings[0].rating}
</p>


<p>
Age: {rankings[0].age}
</p>



</div>





{#if rankings[1]}



<div class="rank second">


<h2>
🥈 2nd Place
</h2>


<h3>
{rankings[1].name}
</h3>


<p>
Rating: {rankings[1].rating}
</p>


<p>
Age: {rankings[1].age}
</p>


</div>


{/if}







{#if rankings[2]}



<div class="rank third">


<h2>
🥉 3rd Place
</h2>


<h3>
{rankings[2].name}
</h3>


<p>
Rating: {rankings[2].rating}
</p>


<p>
Age: {rankings[2].age}
</p>


</div>



{/if}



</div>



{/if}



<button
on:click={refresh}
>

Refresh Rankings

</button>


</div>





<style>


.container{

padding:30px;

text-align:center;

}



.ranking{

display:flex;

justify-content:center;

gap:30px;

flex-wrap:wrap;

}



.rank{


background:white;

width:250px;

padding:25px;

border-radius:15px;

box-shadow:0 0 10px #ccc;

}



.first{

border-top:8px solid gold;

}



.second{

border-top:8px solid silver;

}



.third{

border-top:8px solid #cd7f32;

}



.empty{

background:white;

padding:30px;

margin:30px;

border-radius:10px;

}



button{

margin-top:30px;

padding:10px 20px;

cursor:pointer;

}



</style>